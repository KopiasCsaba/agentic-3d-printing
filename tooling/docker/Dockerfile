FROM docker.io/library/python:3.13-slim-trixie@sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7 AS python
FROM docker.io/mikefarah/yq:4.44.3@sha256:5b3d851bf28b04ef902fee86305f4dd7e063919c1cafedab2042adb16221c025 AS yq
FROM docker.io/openscad/openscad:dev@sha256:70cd2a005061cea386e027816068662007551d374c51abc1bb9feec992819867

USER root
COPY --from=python /usr/local/ /usr/local/
COPY --from=yq /usr/bin/yq /usr/local/bin/yq
RUN /usr/local/bin/python3 -m venv --without-pip /opt/venv

ENV QT_QPA_PLATFORM=offscreen
WORKDIR /workspace
ENTRYPOINT ["/opt/venv/bin/python", "tooling/build.py"]
