package se.stuk.rurik;

import android.app.Activity;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.view.Gravity;
import android.view.View;
import android.webkit.WebView;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import org.json.JSONArray;
import org.json.JSONObject;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.UUID;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.TimeUnit;

/** Registers every installation and verifies access with the server, including on resume. */
final class RemoteAccess {
    private final Activity activity;
    private final WebView webView;
    private final SharedPreferences preferences;
    private final String installationID, database, endpoint, apiKey;
    private final LinearLayout gate;
    private final TextView message;
    private final Button retry;
    private final ScheduledExecutorService executor = Executors.newSingleThreadScheduledExecutor();
    private ScheduledFuture<?> timer;
    private volatile long generation;

    RemoteAccess(Activity activity, WebView webView, FrameLayout container) {
        this.activity = activity;
        this.webView = webView;
        preferences = activity.getSharedPreferences("gcp-access", 0);
        installationID = preferences.getString("installationID", UUID.randomUUID().toString());
        preferences.edit().putString("installationID", installationID).apply();
        database = "projects/" + activity.getString(R.string.gcp_project_id) + "/databases/(default)";
        endpoint = "https://firestore.googleapis.com/v1/" + database + "/documents";
        apiKey = activity.getString(R.string.gcp_api_key);
        gate = new LinearLayout(activity);
        gate.setOrientation(LinearLayout.VERTICAL);
        gate.setGravity(Gravity.CENTER);
        gate.setPadding(40, 40, 40, 40);
        gate.setBackgroundColor(Color.BLACK);
        message = new TextView(activity);
        message.setTextColor(Color.WHITE);
        message.setTextSize(22);
        message.setGravity(Gravity.CENTER);
        gate.addView(message);
        retry = new Button(activity);
        retry.setText("Försök igen");
        retry.setOnClickListener(view -> start());
        gate.addView(retry);
        TextView identifier = new TextView(activity);
        identifier.setText("Installations-ID: " + installationID);
        identifier.setTextColor(Color.LTGRAY);
        identifier.setTextSize(12);
        identifier.setGravity(Gravity.CENTER);
        identifier.setTextIsSelectable(true);
        identifier.setPadding(0, 30, 0, 0);
        gate.addView(identifier);
        container.addView(gate, new FrameLayout.LayoutParams(-1, -1));
        show("Ansluter…", false);
    }

    void publishID() {
        webView.evaluateJavascript("window.STUKInstallationID=" + JSONObject.quote(installationID), null);
    }

    void start() {
        pause();
        long run = ++generation;
        show("Ansluter…", false);
        timer = executor.scheduleWithFixedDelay(() -> verify(run), 0, 30, TimeUnit.SECONDS);
    }

    void pause() {
        generation++;
        if (timer != null) { timer.cancel(false); timer = null; }
    }

    void close() { pause(); executor.shutdownNow(); }

    private void show(String text, boolean canRetry) {
        message.setText(text);
        retry.setVisibility(canRetry ? View.VISIBLE : View.GONE);
        gate.setVisibility(View.VISIBLE);
        webView.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS);
        webView.setVisibility(View.INVISIBLE);
    }

    private void verify(long run) {
        try {
            String documentPath = "/installations/" + installationID;
            JSONObject installation = request(documentPath, null, true);
            if (installation == null) {
                if (preferences.getBoolean("registered", false)) throw new IllegalStateException("Missing installation");
                JSONObject fields = new JSONObject()
                    .put("disabled", new JSONObject().put("booleanValue", false))
                    .put("name", string("Rurik Hagman"))
                    .put("platform", string("android"))
                    .put("bundleID", string(activity.getPackageName()))
                    .put("appVersion", string(BuildConfig.VERSION_NAME));
                JSONObject write = new JSONObject()
                    .put("update", new JSONObject().put("name", database + "/documents" + documentPath).put("fields", fields))
                    .put("currentDocument", new JSONObject().put("exists", false))
                    .put("updateTransforms", new JSONArray().put(timestamp("createdAt")).put(timestamp("lastSeenAt")));
                request(":commit", new JSONObject().put("writes", new JSONArray().put(write)), false);
                installation = request(documentPath, null, false);
            }
            boolean disabled = installation.getJSONObject("fields").getJSONObject("disabled").getBoolean("booleanValue");
            preferences.edit().putBoolean("registered", true).apply();
            JSONObject legacy = request("/users/" + activity.getString(R.string.gcp_legacy_person_number), null, true);
            if (legacy != null) {
                JSONObject fields = legacy.optJSONObject("fields");
                JSONObject flag = fields == null ? null : fields.optJSONObject("disabled");
                disabled |= flag != null && flag.optBoolean("booleanValue", false);
            }
            JSONObject heartbeat = new JSONObject()
                .put("update", new JSONObject().put("name", database + "/documents" + documentPath)
                    .put("fields", new JSONObject().put("name", string("Rurik Hagman"))))
                .put("updateMask", new JSONObject().put("fieldPaths", new JSONArray().put("name")))
                .put("currentDocument", new JSONObject().put("exists", true))
                .put("updateTransforms", new JSONArray().put(timestamp("lastSeenAt")));
            request(":commit", new JSONObject().put("writes", new JSONArray().put(heartbeat)), false);
            final boolean blocked = disabled;
            activity.runOnUiThread(() -> {
                if (run != generation) return;
                if (blocked) show("Appen är inaktiverad", false);
                else {
                    publishID();
                    gate.setVisibility(View.GONE);
                    webView.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_AUTO);
                    webView.setVisibility(View.VISIBLE);
                }
            });
        } catch (Exception error) {
            activity.runOnUiThread(() -> {
                if (run == generation) show("Kunde inte verifiera åtkomsten.\nAnslut till internet och försök igen.", true);
            });
        }
    }

    private static JSONObject string(String value) throws org.json.JSONException {
        return new JSONObject().put("stringValue", value);
    }
    private static JSONObject timestamp(String field) throws org.json.JSONException {
        return new JSONObject().put("fieldPath", field).put("setToServerValue", "REQUEST_TIME");
    }
    private JSONObject request(String path, JSONObject body, boolean allowMissing) throws Exception {
        HttpURLConnection connection = (HttpURLConnection) new URL(endpoint + path + "?key=" + apiKey).openConnection();
        connection.setConnectTimeout(10000);
        connection.setReadTimeout(10000);
        connection.setUseCaches(false);
        try {
            if (body != null) {
                connection.setRequestMethod("POST");
                connection.setDoOutput(true);
                connection.setRequestProperty("Content-Type", "application/json");
                try (java.io.OutputStream output = connection.getOutputStream()) {
                    output.write(body.toString().getBytes(StandardCharsets.UTF_8));
                }
            }
            int status = connection.getResponseCode();
            if (status == 404 && allowMissing) return null;
            if (status < 200 || status >= 300) throw new java.io.IOException("Access check HTTP " + status);
            try (InputStream input = connection.getInputStream()) {
                java.io.ByteArrayOutputStream bytes = new java.io.ByteArrayOutputStream();
                byte[] buffer = new byte[4096];
                int count;
                while ((count = input.read(buffer)) != -1) bytes.write(buffer, 0, count);
                return new JSONObject(bytes.toString("UTF-8"));
            }
        } finally { connection.disconnect(); }
    }
}
