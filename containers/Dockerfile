FROM condaforge/miniforge3:24.11.3-0
ARG ENV_NAME
ARG USE_LOCK=0
COPY environments/${ENV_NAME}.yml /tmp/environment.yml
COPY locks/linux-64/ /tmp/locks/
RUN conda config --set channel_priority strict && if [ "$USE_LOCK" = 1 ]; then conda create -y -n "$ENV_NAME" --file "/tmp/locks/$ENV_NAME.txt"; else conda env create --file /tmp/environment.yml; fi && conda clean -afy
ENV PATH="/opt/conda/envs/${ENV_NAME}/bin:${PATH}"
ENTRYPOINT []
WORKDIR /work
