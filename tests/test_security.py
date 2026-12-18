
import os
import re
from pathlib import Path


def test_search_sql_injection(client):
    response = client.get(
        "/tasks/search",
        query_string={"q": "' OR '1'='1"}
    )

    assert response.status_code == 200
    assert response.get_json() == []


def test_yaml_python_object_rejected(client, monkeypatch):
    executed_commands = []

    monkeypatch.setattr(
        os,
        "system",
        lambda command: executed_commands.append(command)
    )

    payload = '!!python/object/apply:os.system ["echo SECURITY_TEST"]'

    response = client.post(
        "/tasks/import",
        data=payload,
        content_type="application/x-yaml"
    )

    assert response.status_code == 400
    assert executed_commands == []


def test_development_server_is_not_exposed():
    wsgi_path = Path(__file__).resolve().parents[1] / "wsgi.py"
    source = wsgi_path.read_text(encoding="utf-8")

    assert not re.search(r"\bdebug\s*=\s*True\b", source)
    assert not re.search(
        r"\bhost\s*=\s*['\"]0\.0\.0\.0['\"]",
        source
    )
