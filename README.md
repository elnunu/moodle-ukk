# moodle-ukk

Custom Moodle image based on `moodlehq/moodle-php-apache:8.3`.

## Build

```sh
docker build -t moodle-ukk .
```

The build fetches the newest Moodle `MOODLE_*_STABLE` branch from the official
Moodle GitHub repository. Rebuild the image to pick up a newer stable branch.
The source is installed in `/var/www/html` and owned by `www-data`.

PHP upload limits are configured in `custom-php.ini`:
`upload_max_filesize` and `post_max_size` are `512M`, and
`max_execution_time` is `300` seconds. The external Nginx reverse proxy must
also allow requests up to `512M` (for example, with `client_max_body_size
512M;`). Set Moodle's maximum upload size in Site administration to match.

The container starts Apache and runs Moodle's CLI cron every minute. Cron
output is written to `/var/log/moodle-cron.log` inside the container.