FROM ruby:4.0.10-alpine

ENV RAILS_ENV=production
ENV BUNDLE_WITHOUT="development:test"

WORKDIR /app

RUN apk add --no-cache libpq libstdc++

RUN addgroup -g 2000 app && adduser -u 2000 -G app -s /bin/sh -D -h /home/app app

COPY --chown=app:app ./Gemfile ./Gemfile.lock ./

RUN apk add --no-cache build-base git libpq-dev yaml-dev && bundle install && apk del --no-cache build-base git libpq-dev yaml-dev && rm -rf ~/.bundle /usr/local/bundle/cache

COPY --chown=app:app ./bin ./bin
COPY --chown=app:app ./app ./app
COPY --chown=app:app ./config ./config
COPY --chown=app:app ./db ./db
COPY --chown=app:app ./lib ./lib
COPY --chown=app:app ./public ./public
COPY --chown=app:app LICENSE README.md Rakefile config.ru ./

RUN mkdir -p log tmp/cache tmp/pids tmp/sockets && \
    SECRET_KEY_BASE_DUMMY=1 ./bin/rails assets:precompile && \
    bundle exec bootsnap precompile -j 1 --gemfile app/ lib/ && \
    chown -R app:app log tmp public/assets

RUN mkdir -p /data && chown app:app /data

USER app
ENV HOME=/home/app
ENV WORKDIR=/data

ENTRYPOINT ["/app/bin/docker-entrypoint"]

EXPOSE 3000
CMD ["./bin/rails", "server"]
