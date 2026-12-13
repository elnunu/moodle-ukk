FROM moodlehq/moodle-php-apache:8.3

COPY custom-php.ini /usr/local/etc/php/conf.d/custom-php.ini

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends cron git ca-certificates; \
    rm -rf /var/lib/apt/lists/*; \
    branch="$(git ls-remote --heads https://github.com/moodle/moodle.git 'MOODLE_*_STABLE' \
        | awk -F/ '/refs\/heads\/MOODLE_[0-9]+_STABLE$/ { print $NF }' \
        | sort -V \
        | tail -n 1)"; \
    test -n "$branch"; \
    git clone --depth 1 --branch "$branch" https://github.com/moodle/moodle.git /var/www/html; \
    rm -rf /var/www/html/.git; \
    chown -R www-data:www-data /var/www/html; \
    chmod -R u+rwX,go+rX /var/www/html; \
    printf '%s\n' '* * * * * www-data /usr/local/bin/php /var/www/html/admin/cli/cron.php >> /var/log/moodle-cron.log 2>&1' \
        > /etc/cron.d/moodle; \
    chmod 0644 /etc/cron.d/moodle; \
    touch /var/log/moodle-cron.log; \
    chown www-data:www-data /var/log/moodle-cron.log

CMD ["sh", "-c", "cron && exec apache2-foreground"]
