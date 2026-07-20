<?php

function getCaptchaConfig() {
    $apiUrl = "http://192.168.18.218:5000/api/config/captcha";

    $ch = curl_init($apiUrl);

    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);

    $response = curl_exec($ch);

    curl_close($ch);

    $data = json_decode($response, true);

    if (!$data || !isset($data['success'])) {
        return [
            'enabled' => false,
            'siteKey' => ''
        ];
    }

    return [
        'enabled' => $data['enabled'],
        'siteKey' => $data['siteKey']
    ];
}