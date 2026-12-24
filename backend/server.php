<?php

$publicPath = getcwd();
$uri = urldecode(
    parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH) ?? ''
);
$origin = $_SERVER['HTTP_ORIGIN'] ?? '';
$isAllowedOrigin = preg_match(
    '#^http://localhost(?::\d+)?$#D',
    $origin
) === 1;

$storageRoot = realpath($publicPath.'/storage');
$requestedFile = realpath($publicPath.$uri);
$isPublicStorageFile = str_starts_with($uri, '/storage/')
    && $storageRoot !== false
    && $requestedFile !== false
    && str_starts_with(
        strtolower($requestedFile),
        strtolower($storageRoot.DIRECTORY_SEPARATOR)
    )
    && is_file($requestedFile);

if ($isPublicStorageFile) {
    if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
        $requestedMethod = strtoupper(
            $_SERVER['HTTP_ACCESS_CONTROL_REQUEST_METHOD'] ?? ''
        );

        if (
            !$isAllowedOrigin ||
            !in_array($requestedMethod, ['GET', 'HEAD'], true)
        ) {
            http_response_code(403);
            exit;
        }

        header('Access-Control-Allow-Origin: '.$origin);
        header('Vary: Origin');
        header('Access-Control-Allow-Methods: GET, HEAD, OPTIONS');
        header('Access-Control-Allow-Headers: Accept, Authorization, Content-Type, Origin, X-Requested-With, X-CSRF-TOKEN, X-XSRF-TOKEN');
        header('Access-Control-Max-Age: 600');
        http_response_code(204);
        exit;
    }

    if (
        $isAllowedOrigin &&
        in_array($_SERVER['REQUEST_METHOD'], ['GET', 'HEAD'], true)
    ) {
        header('Access-Control-Allow-Origin: '.$origin);
        header('Vary: Origin');

        $mimeType = mime_content_type($requestedFile);
        if ($mimeType !== false) {
            header('Content-Type: '.$mimeType);
        }

        header('Content-Length: '.filesize($requestedFile));

        if ($_SERVER['REQUEST_METHOD'] === 'GET') {
            readfile($requestedFile);
        }

        exit;
    }
}

if ($uri !== '/' && file_exists($publicPath.$uri)) {
    return false;
}

$formattedDateTime = date('D M j H:i:s Y');
$requestMethod = $_SERVER['REQUEST_METHOD'];
$remoteAddress = $_SERVER['REMOTE_ADDR'].':'.$_SERVER['REMOTE_PORT'];

file_put_contents(
    'php://stdout',
    "[$formattedDateTime] $remoteAddress [$requestMethod] URI: $uri\n"
);

require_once $publicPath.'/index.php';
