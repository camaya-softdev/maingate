#!/bin/bash

composer install

php artisan storage:link

php artisan websockets:serve --host=0.0.0.0 --port=6001 &

exec "$@"
