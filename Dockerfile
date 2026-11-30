# ST588_Final-Project
FROM rocker/tidyverse:4.5.2

RUN apt-get update \
    && apt-get install -y --no-install-recommends libsodium-dev \
    && rm -rf /var/lib/apt/lists/*

RUN install2.r --error --skipinstalled plumber tidymodels ranger

WORKDIR /app
COPY plumber.R melbourne_model.rds ./
COPY data/Melbourne_housing_FULL.csv data/

EXPOSE 8000
CMD ["Rscript", "-e", "plumber::pr_run(plumber::pr('plumber.R'), host = '0.0.0.0', port = 8000)"]