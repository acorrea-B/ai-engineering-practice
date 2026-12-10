import pytest

from solution import LLMOutputError, parse_llm_output

def test_plain_json():
    raw = '{"category": "fraud", "confidence": 0.92, "needs_human": false}'
    assert parse_llm_output(raw) == {"category": "fraud", "confidence": 0.92, "needs_human": False}


def test_fenced_json():
    raw = 'Here you go:\n```json\n{"category": "card_block", "confidence": 0.8, "needs_human": false}\n```'
    assert parse_llm_output(raw)["category"] == "card_block"


def test_text_around_json():
    raw = 'Sure! {"category": "other", "confidence": 1, "needs_human": false} Hope it helps.'
    assert parse_llm_output(raw)["confidence"] == 1


def test_low_confidence_forces_human():
    raw = '{"category": "transfer_issue", "confidence": 0.5, "needs_human": false}'
    assert parse_llm_output(raw)["needs_human"] is True


def test_extra_keys_dropped():
    raw = '{"category": "fraud", "confidence": 0.9, "needs_human": true, "reason": "x"}'
    assert set(parse_llm_output(raw)) == {"category", "confidence", "needs_human"}


@pytest.mark.parametrize("raw", [
    "no json here",
    '{"category": "fraud", "confidence": 0.9}',                          # missing key
    '{"category": "loans", "confidence": 0.9, "needs_human": true}',     # unknown category
    '{"category": "fraud", "confidence": 1.5, "needs_human": true}',     # out of range
    '{"category": "fraud", "confidence": "high", "needs_human": true}',  # wrong type
    '{"category": "fraud", "confidence": true, "needs_human": true}',    # bool is not a number
    '{"category": "fraud", "confidence": 0.9, "needs_human": "yes"}',    # wrong type
    '{"category": "fraud", "confidence": 0.9, "needs_human": true',      # truncated
    '["fraud", 0.9, true]',                                              # not an object
])
def test_invalid_outputs_raise(raw):
    with pytest.raises(LLMOutputError):
        parse_llm_output(raw)
