#!/usr/bin/env python3
"""Seed fictitious local catalogs for the Turmas/Aulas demonstration. Run from base."""
import json
import os
from pathlib import Path
import subprocess
from urllib.error import HTTPError
from urllib.request import Request, ProxyHandler, build_opener

ROOT = Path(__file__).resolve().parents[1]
HTTP = build_opener(ProxyHandler({}))


def call(method, url, token=None, body=None, expected=(200,)):
    headers = {'Content-Type': 'application/json'}
    if token:
        headers['Authorization'] = 'Bearer ' + token
    request = Request(url, data=None if body is None else json.dumps(body).encode(), headers=headers, method=method)
    try:
        response = HTTP.open(request, timeout=20)
    except HTTPError as error:
        response = error
    with response:
        status, raw = response.code, response.read()
    if status not in expected:
        raise RuntimeError(f'{method} {url.split("?")[0]}: HTTP {status}')
    return json.loads(raw) if raw else None


def main():
    if os.getenv('DEMO_CONFIRM_LOCAL') != 'yes':
        raise SystemExit('Local development only: run with DEMO_CONFIRM_LOCAL=yes.')
    names = ['Ana Demo', 'Bruno Demo', 'Carla Demo']
    employees = [{
        'id': f'de020000-0000-4000-8000-{index:012d}',
        'registrationNumber': f'DEMO-G02-{index:03d}', 'name': name,
        'salary': 1000, 'hireDate': '2026-01-01', 'position': 'Professor de demonstração',
        'status': 'Active', 'enabled': True, 'dependents': [],
        'email': f'demo.g02.{index}@example.invalid',
    } for index, name in enumerate(names, 1)]
    # Development fixtures only. Keep existing records and credentials unchanged.
    source = '''import { MongoClient } from 'mongodb';
const client = new MongoClient(process.env.MONGODB_URI);
await client.connect();
try {
  const collection = client.db().collection('employees');
  for (const employee of EMPLOYEES) {
    await collection.updateOne({id: employee.id}, {$setOnInsert: employee}, {upsert: true});
  }
} finally { await client.close(); }
'''.replace('EMPLOYEES', json.dumps(employees))
    subprocess.run(['docker', 'compose', 'exec', '-T', 'employees', 'node', '--input-type=module'],
                   input=source, text=True, cwd=ROOT, check=True)
    oauth = os.getenv('DEMO_OAUTH_URL', 'http://localhost:8181')
    bff = os.getenv('DEMO_BFF_URL', 'http://localhost:8180')
    token = call('POST', oauth + '/login', body={
        'username': os.getenv('DEMO_USERNAME', 'coordinator@pucrs.br'),
        'password': os.getenv('DEMO_PASSWORD', 'a12345678'),
    }, expected=(201,))['access_token']
    # Seed via the domain: BFF collection composition needs all employee links present.
    admin = call('POST', oauth + '/login', body={
        'username': os.getenv('DEMO_ADMIN_USERNAME', 'admin@pucrs.br'),
        'password': os.getenv('DEMO_ADMIN_PASSWORD', os.getenv('DEMO_PASSWORD', 'a12345678')),
    }, expected=(201,))['access_token']
    professors_url = os.getenv('DEMO_PROFESSORS_URL', 'http://localhost:8186') + '/api/v1/professors'
    professors = call('GET', professors_url, token)
    for employee in employees:
        professor = next((p for p in professors if p['employeeId'] == employee['id']), None)
        if professor is None:
            professor = call('POST', professors_url, admin, {
                'employeeId': employee['id'], 'active': True,
                'startDate': '2026-01-01', 'appointment': 'permanent',
            }, expected=(201,))
        print(f"Professor: {employee['name']} — {professor['_id']}")
    courses = call('GET', bff + '/api/v1/courses', token)
    for index, title in enumerate(['Construção de Software', 'Engenharia de Software', 'Sistemas Distribuídos'], 1):
        code = f'DEMO-G02-{index:03d}'
        course = next((c for c in courses if c['code'] == code), None)
        if course is None:
            course = call('POST', bff + '/api/v1/courses', admin, {
                'code': code, 'name': title + ' (DEMO)', 'workloadHours': 60,
                'bibliographicReferences': [{'title': 'Software Engineering', 'authors': 'Ian Sommerville', 'type': 'BASIC'}],
                'syllabusItems': [{'kind': 'CONTENT', 'statement': 'Conteúdo de demonstração', 'order': 1}],
            }, expected=(201,))
        print(f"Disciplina: {code} — {course['id']}")
    result = call('GET', bff + '/api/v1/professors', token)
    assert all(any(p['employeeId'] == e['id'] for p in result) for e in employees)
    print('OK: catálogos de disciplinas e professores disponíveis pelo BFF.')


if __name__ == '__main__':
    main()
