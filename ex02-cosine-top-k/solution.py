"""Exercise 02: cosine similarity and top-k retrieval (the "R" in RAG).

A bank's support assistant stores each FAQ article as an embedding vector.
Given the embedding of a customer question, return the most similar articles.

Implement both functions. Standard library only (no numpy).

cosine_similarity(a, b) -> float
  - cos(a, b) = dot(a, b) / (|a| * |b|)
  - Raise ValueError if the vectors are empty or have different lengths.
  - If either vector has norm 0, return 0.0 (nothing to compare).

top_k(query, documents, k, min_score=None) -> list[tuple[str, float]]
  - documents: dict mapping article_id -> embedding vector.
  - Return the k most similar (article_id, score) pairs, highest score first.
  - Ties: order by article_id ascending, so the result is deterministic.
  - If k is greater than the number of documents, return all of them.
  - Raise ValueError if k < 1.
  - Raise ValueError if any document's vector length differs from the query's.
  - min_score (optional): drop results whose score is below it.
"""


def cosine_similarity(a: list[float], b: list[float]) -> float:
    raise NotImplementedError


def top_k(
    query: list[float],
    documents: dict[str, list[float]],
    k: int,
    min_score: float | None = None,
) -> list[tuple[str, float]]:
    raise NotImplementedError
