FROM nginxinc/nginx-unprivileged:stable-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY HistoryCleaner.ps1 /usr/share/nginx/html/HistoryCleaner.ps1
USER root
RUN cd /usr/share/nginx/html && sha256sum HistoryCleaner.ps1 > HistoryCleaner.ps1.sha256 && chmod 0444 HistoryCleaner.ps1 HistoryCleaner.ps1.sha256
USER 101
EXPOSE 8080
