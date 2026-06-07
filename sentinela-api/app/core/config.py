from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Configuracao da aplicacao, carregada de variaveis de ambiente / .env."""

    app_name: str = "Sentinela API"
    app_version: str = "1.0.0"

    secret_key: str = "dev-secret-change-me"
    algorithm: str = "HS256"
    access_token_expire_minutes: int = 720

    database_url: str = "sqlite:///./sentinela.db"

    # Chave NASA FIRMS. Vazia => modo demonstracao (dados simulados).
    firms_map_key: str = ""

    cors_origins: str = "*"

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    @property
    def cors_origins_list(self) -> list[str]:
        if self.cors_origins.strip() == "*":
            return ["*"]
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]

    @property
    def firms_demo_mode(self) -> bool:
        return not self.firms_map_key.strip()


@lru_cache
def get_settings() -> Settings:
    return Settings()


settings = get_settings()
