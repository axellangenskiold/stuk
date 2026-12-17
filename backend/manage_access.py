#!/usr/bin/env python3
"""Manage STUK installation access with the administrator's local gcloud login."""
import argparse
import json
import plistlib
import subprocess
import tempfile
import urllib.error
import urllib.request
import uuid
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJECT = 'stuk-f94a0'
DATABASE = f'projects/{PROJECT}/databases/(default)'
FIRESTORE = f'https://firestore.googleapis.com/v1/{DATABASE}/documents'
RULES = f'https://firebaserules.googleapis.com/v1/projects/{PROJECT}'


def request(url, method='GET', body=None, admin=True):
    headers = {'Content-Type': 'application/json'}
    if admin:
        headers.update({'Authorization': 'Bearer ' + TOKEN, 'x-goog-user-project': PROJECT})
    else:
        url += ('&' if '?' in url else '?') + 'key=' + API_KEY
    payload = json.dumps(body).encode() if body is not None else None
    try:
        with urllib.request.urlopen(urllib.request.Request(url, data=payload, headers=headers, method=method), timeout=30) as response:
            data = response.read()
            return response.status, json.loads(data) if data else {}
    except urllib.error.HTTPError as error:
        return error.code, json.load(error)


def checked(*args, **kwargs):
    status, data = request(*args, **kwargs)
    if status >= 300:
        raise RuntimeError(f'HTTP {status}: {data.get("error", {}).get("message", "request failed")}')
    return data


def deploy():
    source = {'files': [{'name': 'firestore.rules', 'content': (ROOT / 'backend/firestore.rules').read_text()}]}
    validation = checked(RULES + ':test', 'POST', {'source': source})
    errors = [issue for issue in validation.get('issues', []) if issue.get('severity') == 'ERROR']
    if errors:
        raise RuntimeError(json.dumps(errors))
    previous = checked(RULES + '/releases/cloud.firestore')
    backup = Path(tempfile.gettempdir()) / ('stuk-gcp-rules-' + datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%SZ') + '.json')
    backup.write_text(json.dumps(previous, indent=2) + '\n')
    ruleset = checked(RULES + '/rulesets', 'POST', {'source': source})
    release = checked(RULES + '/releases/cloud.firestore', 'PATCH', {
        'release': {'name': previous['name'], 'rulesetName': ruleset['name']}, 'updateMask': 'rulesetName'
    })
    print(json.dumps({'deployed': release['rulesetName'], 'previousReleaseBackup': str(backup)}))


def set_disabled(installation_id, disabled):
    # Require an existing installation; a typo must never create a new access record.
    uuid.UUID(installation_id)
    return checked(FIRESTORE + '/installations/' + installation_id + '?updateMask.fieldPaths=disabled&currentDocument.exists=true',
                   'PATCH', {'fields': {'disabled': {'booleanValue': disabled}}})


def verify():
    installation_id = str(uuid.uuid4())
    name = DATABASE + '/documents/installations/' + installation_id
    fields = {'disabled': {'booleanValue': False}, 'platform': {'stringValue': 'ios'},
              'bundleID': {'stringValue': 'se.stuk.access-verification'}, 'appVersion': {'stringValue': 'test'}}
    transforms = [{'fieldPath': field, 'setToServerValue': 'REQUEST_TIME'} for field in ('createdAt', 'lastSeenAt')]
    try:
        checked(FIRESTORE + ':commit', 'POST', {'writes': [{'update': {'name': name, 'fields': fields},
                'currentDocument': {'exists': False}, 'updateTransforms': transforms}]}, admin=False)
        print('PASS: new installation registers enabled')
        data = checked('https://firestore.googleapis.com/v1/' + name, admin=False)
        assert data['fields']['disabled']['booleanValue'] is False
        status, _ = request(FIRESTORE + '/installations', admin=False)
        assert status == 403, f'Client listing returned {status}'
        print('PASS: clients cannot list installations')
        set_disabled(installation_id, True)
        data = checked('https://firestore.googleapis.com/v1/' + name, admin=False)
        assert data['fields']['disabled']['booleanValue'] is True
        status, _ = request('https://firestore.googleapis.com/v1/' + name + '?updateMask.fieldPaths=disabled',
                            'PATCH', {'fields': {'disabled': {'booleanValue': False}}}, admin=False)
        assert status == 403, f'Client re-enabling returned {status}'
        status, _ = request('https://firestore.googleapis.com/v1/' + name, 'DELETE', admin=False)
        assert status == 403, f'Client deletion returned {status}'
        print('PASS: only admin access can disable, enable, or delete an installation')
        checked(FIRESTORE + ':commit', 'POST', {'writes': [{'update': {'name': name},
                'updateMask': {'fieldPaths': []}, 'currentDocument': {'exists': True},
                'updateTransforms': [{'fieldPath': 'lastSeenAt', 'setToServerValue': 'REQUEST_TIME'}]}]}, admin=False)
        data = checked('https://firestore.googleapis.com/v1/' + name, admin=False)
        assert data['fields']['disabled']['booleanValue'] is True
        print('PASS: heartbeat preserves disabled access')
        checked(FIRESTORE + ':commit', 'POST', {'writes': [{'update': {'name': name, 'fields': {'name': {'stringValue': 'Changed Name'}}},
                'updateMask': {'fieldPaths': ['name']}, 'currentDocument': {'exists': True},
                'updateTransforms': [{'fieldPath': 'lastSeenAt', 'setToServerValue': 'REQUEST_TIME'}]}]}, admin=False)
        data = checked('https://firestore.googleapis.com/v1/' + name, admin=False)
        assert data['fields']['name']['stringValue'] == 'Changed Name'
        assert data['fields']['disabled']['booleanValue'] is True
        print('PASS: entered name updates without changing disabled access')
        set_disabled(installation_id, False)
        data = checked('https://firestore.googleapis.com/v1/' + name, admin=False)
        assert data['fields']['disabled']['booleanValue'] is False
        status, _ = request(FIRESTORE + '/users/access-verification-' + installation_id, 'PATCH',
                            {'fields': {'disabled': {'booleanValue': False}}}, admin=False)
        assert status == 403, f'Client legacy access write returned {status}'
        print('PASS: clients cannot overwrite legacy access controls')
    finally:
        checked('https://firestore.googleapis.com/v1/' + name, 'DELETE')
        request(FIRESTORE + '/users/access-verification-' + installation_id, 'DELETE')


def list_installations():
    page_token = ''
    while True:
        suffix = '?pageSize=100' + ('&pageToken=' + page_token if page_token else '')
        data = checked(FIRESTORE + '/installations' + suffix)
        for document in data.get('documents', []):
            fields = document.get('fields', {})
            print(json.dumps({'id': document['name'].rsplit('/', 1)[-1],
                              'disabled': fields.get('disabled', {}).get('booleanValue'),
                              'name': fields.get('name', {}).get('stringValue'),
                              'platform': fields.get('platform', {}).get('stringValue'),
                              'bundleID': fields.get('bundleID', {}).get('stringValue'),
                              'lastSeenAt': fields.get('lastSeenAt', {}).get('timestampValue')}))
        page_token = data.get('nextPageToken')
        if not page_token:
            break


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['deploy', 'verify', 'list', 'enable', 'disable'])
    parser.add_argument('installation_id', nargs='?')
    args = parser.parse_args()
    TOKEN = subprocess.run(['gcloud', 'auth', 'print-access-token'], check=True, capture_output=True, text=True).stdout.strip()
    with (ROOT / 'stuk/GoogleService-Info.plist').open('rb') as config:
        API_KEY = plistlib.load(config)['API_KEY']
    if args.action == 'deploy': deploy()
    elif args.action == 'verify': verify()
    elif args.action == 'list': list_installations()
    elif args.installation_id:
        set_disabled(args.installation_id, args.action == 'disable')
        print(args.action + 'd ' + args.installation_id)
    else: parser.error('enable and disable require an installation ID')
