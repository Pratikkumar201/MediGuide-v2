# Copyright 2026 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

FROM python:3.12-slim

# Create non-root user (required by HF Spaces Docker)
RUN useradd -m -u 1000 user
USER user
ENV PATH="/home/user/.local/bin:$PATH"

WORKDIR /home/user/app

COPY --chown=user requirements.txt .

# ── Step 1: Install core deps ────────────────────────────────────────────────
# google-adk==2.1.0 pulls in websockets>=15.0.1,<16.
# This is incompatible with gradio-client's declared websockets<13 constraint,
# but we handle that below with --no-deps.
RUN pip install --no-cache-dir \
    -r requirements.txt \
    "uvicorn>=0.14.0"

# ── Step 2: Install gradio-client WITHOUT dependency resolution ───────────────
# Skips the websockets<13.0 constraint. websockets 15.x is compatible at
# runtime for our use case (we run a Gradio SERVER, not a Gradio client).
RUN pip install --no-cache-dir --no-deps "gradio-client==1.3.0"

# ── Step 3: Install gradio server WITHOUT dependency resolution ───────────────
# gradio-client is already present from Step 2. Other deps are installed next.
RUN pip install --no-cache-dir --no-deps "gradio==4.44.1"

# ── Step 4: Install gradio's remaining runtime dependencies ───────────────────
# Packages already installed from google-adk (fastapi, pydantic, httpx,
# python-multipart, pyyaml, anyio, packaging, typer) are safe to list here —
# pip will simply skip re-installing satisfied packages.
RUN pip install --no-cache-dir \
    "aiofiles>=22.0,<24.0" \
    "anyio>=3.0,<5.0" \
    "ffmpy" \
    "fsspec" \
    "huggingface-hub>=0.19.3" \
    "importlib-resources>=1.3,<7.0" \
    "jinja2<4.0" \
    "markupsafe~=2.0" \
    "matplotlib~=3.0" \
    "numpy>=1.0,<3.0" \
    "orjson~=3.0" \
    "pandas>=1.0,<3.0" \
    "pillow>=8.0,<11.0" \
    "pydub" \
    "ruff>=0.2.2" \
    "semantic-version~=2.0" \
    "tomlkit==0.12.0" \
    "typer>=0.12,<1.0" \
    "urllib3~=2.0"

# Copy application code
COPY --chown=user . .

# HF Spaces Docker apps must listen on 7860
EXPOSE 7860
ENV GRADIO_SERVER_PORT=7860
ENV GRADIO_SERVER_NAME=0.0.0.0

CMD ["python", "app.py"]