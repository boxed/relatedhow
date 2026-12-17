FROM python:3.12-slim

# The tree view renders its graph with graphviz's dot
RUN apt-get update \
    && apt-get install -y --no-install-recommends graphviz \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONUNBUFFERED=1 \
    UV_PROJECT_ENVIRONMENT=/venv \
    UV_COMPILE_BYTECODE=1 \
    PATH=/venv/bin:$PATH \
    PORT=5000

WORKDIR /app

COPY --from=ghcr.io/astral-sh/uv:0.13.4 /uv /usr/local/bin/uv
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-cache

COPY . .
RUN python manage.py collectstatic --noinput

EXPOSE 5000
CMD ["gunicorn", "relatedhow.wsgi", "-t", "36000", "--log-file", "-"]
