# Online demo of SmartHornTest (for example on Hugging Face Spaces).
# It starts from the SmartHornTest image and adds a small web page.
#
# Local test:
#   docker build -t smarthorntest-demo demo/
#   docker run --rm -p 7860:7860 smarthorntest-demo
#   then open http://localhost:7860

ARG BASE=smarthorntest
FROM ${BASE}

RUN pip install --no-cache-dir flask==3.1.0 gunicorn==23.0.0

COPY app.py /opt/demo/app.py

# Hugging Face Spaces runs the container as user 1000 on port 7860
ENV HOME=/tmp JOBS_DIR=/tmp/jobs PORT=7860
EXPOSE 7860
WORKDIR /opt/demo
USER 1000
CMD ["gunicorn", "--bind", "0.0.0.0:7860", "--workers", "1", "--threads", "4", "--timeout", "900", "app:app"]
