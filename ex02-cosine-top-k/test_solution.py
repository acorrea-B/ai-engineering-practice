import pytest

from solution import cosine_similarity, top_k


def test_identical_vectors():
    assert cosine_similarity([1, 2, 3], [1, 2, 3]) == pytest.approx(1.0)


def test_orthogonal_vectors():
    assert cosine_similarity([1, 0], [0, 1]) == pytest.approx(0.0)


def test_opposite_vectors():
    assert cosine_similarity([1, 2], [-1, -2]) == pytest.approx(-1.0)


def test_magnitude_does_not_matter():
    assert cosine_similarity([1, 1], [10, 10]) == pytest.approx(1.0)


def test_zero_vector_returns_zero():
    assert cosine_similarity([0, 0], [1, 2]) == 0.0


@pytest.mark.parametrize("a,b", [([], []), ([1, 2], [1, 2, 3])])
def test_invalid_vectors_raise(a, b):
    with pytest.raises(ValueError):
        cosine_similarity(a, b)


DOCS = {
    "block-card": [0.9, 0.1, 0.0],
    "report-fraud": [0.8, 0.3, 0.1],
    "open-account": [0.0, 0.2, 0.9],
    "transfer-limits": [0.1, 0.9, 0.2],
}


def test_top_k_orders_by_score():
    result = top_k([1.0, 0.1, 0.0], DOCS, 2)
    assert [doc_id for doc_id, _ in result] == ["block-card", "report-fraud"]
    assert result[0][1] >= result[1][1]


def test_top_k_returns_scores():
    result = top_k([1.0, 0.0, 0.0], {"a": [2.0, 0.0, 0.0]}, 1)
    assert result == [("a", pytest.approx(1.0))]


def test_k_larger_than_documents_returns_all():
    assert len(top_k([1.0, 0.0, 0.0], DOCS, 10)) == 4


def test_ties_break_by_id():
    docs = {"b": [1.0, 0.0], "a": [2.0, 0.0], "c": [0.0, 1.0]}
    assert [doc_id for doc_id, _ in top_k([1.0, 0.0], docs, 2)] == ["a", "b"]


def test_min_score_filters():
    result = top_k([1.0, 0.1, 0.0], DOCS, 4, min_score=0.5)
    assert {doc_id for doc_id, _ in result} == {"block-card", "report-fraud"}


def test_k_below_one_raises():
    with pytest.raises(ValueError):
        top_k([1.0, 0.0, 0.0], DOCS, 0)


def test_dimension_mismatch_raises():
    with pytest.raises(ValueError):
        top_k([1.0, 0.0], DOCS, 1)
