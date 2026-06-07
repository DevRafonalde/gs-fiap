"""Cache TTL simples em memoria, reutilizavel pelos servicos de integracao.

Usado para respeitar os limites de uso das APIs publicas gratuitas (ex.:
Nominatim/Overpass pedem ~1 req/s) e para manter o app fluido, evitando
chamadas repetidas para os mesmos parametros em janelas curtas.

Observacao: o cache e por processo (nao compartilhado entre workers). E
suficiente para o cenario da demo; em producao com multiplos workers, troque
por um cache externo (ex.: Redis).
"""
from __future__ import annotations

import time
from typing import Generic, TypeVar

T = TypeVar("T")


class TTLCache(Generic[T]):
    def __init__(self, ttl_seconds: float) -> None:
        self.ttl = ttl_seconds
        self._store: dict[str, tuple[float, T]] = {}

    def get(self, key: str) -> T | None:
        item = self._store.get(key)
        if item is None:
            return None
        ts, value = item
        if time.time() - ts >= self.ttl:
            self._store.pop(key, None)
            return None
        return value

    def set(self, key: str, value: T) -> None:
        self._store[key] = (time.time(), value)

    def clear(self) -> None:
        self._store.clear()
