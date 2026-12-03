import json
from pathlib import Path

import pytest

FIXTURE = Path(__file__).parent / "fixtures" / "sample_cards.json"


@pytest.fixture(scope="session")
def cards():
    return json.loads(FIXTURE.read_text(encoding="utf-8"))
