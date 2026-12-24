<?php

return [
    // Days, weeks and working hours are counted in this time zone. The database stores UTC.
    'timezone' => env('MAAK_TIMEZONE', 'Africa/Cairo'),

    // The client IDs from Google Cloud that may sign in, separated by commas.
    'google_client_ids' => array_filter(explode(',', (string) env('GOOGLE_CLIENT_IDS', ''))),

    // Test payments are accepted without a payment company. Keep this off on a live server.
    'fake_payments' => (bool) env('MAAK_FAKE_PAYMENTS', false),

    // The page that opens a shared trip. The token is added at the end.
    'share_url' => env('MAAK_SHARE_URL', env('APP_URL').'/api/v1/shared/'),
];
