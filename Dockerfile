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

# Install all dependencies from requirements.txt.
# requirements.txt pins gradio>=5.0.0,<7.0.0, which resolves cleanly against
# google-adk==2.1.0's websockets>=15.0.1,<16 constraint (unlike the older
# gradio 4.x line, which required a websockets<13 / --no-deps workaround).
RUN pip install --no-cache-dir \
    -r requirements.txt \
    "uvicorn>=0.14.0"

# Copy application code
COPY --chown=user . .

# HF Spaces Docker apps must listen on 7860
EXPOSE 7860
ENV GRADIO_SERVER_PORT=7860
ENV GRADIO_SERVER_NAME=0.0.0.0

CMD ["python", "app.py"]