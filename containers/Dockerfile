FROM condaforge/miniforge3:24.11.3-0
ARG ENV_NAME
COPY environments/${ENV_NAME}.yml /tmp/environment.yml
RUN conda config --set channel_priority strict && conda env create --file /tmp/environment.yml && conda clean -afy
ENV PATH="/opt/conda/envs/${ENV_NAME}/bin:${PATH}"
ENTRYPOINT []
WORKDIR /work
