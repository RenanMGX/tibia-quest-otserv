<?php
$rawText = isset($_GET['txt']) ? (string) $_GET['txt'] : '';
$text = trim(preg_replace('/[\x00-\x1F\x7F]+/', ' ', $rawText));
if ($text === '') {
	$text = 'OTServer';
} else {
	$text = strtoupper(substr($text, 0, 1)) . substr($text, 1);
}

$size = 18;
$x = 4;
$y = 20;
$sizex = 280;
$sizey = 28;
$fontFile = __DIR__ . '/../images/head/martel.ttf';
$hasFreeType = function_exists('imageftbbox') && function_exists('imagefttext') && is_file($fontFile);

if ($hasFreeType) {
	$bbox = @imageftbbox($size, 0, $fontFile, $text);
	if (is_array($bbox)) {
		$textWidth = (int) abs($bbox[2] - $bbox[0]) + 16;
		if ($textWidth > $sizex) {
			$sizex = min(760, $textWidth);
		}
	}
}

$img = imagecreatetruecolor($sizex, $sizey);
imagealphablending($img, false);
imagesavealpha($img, true);
$transparent = imagecolorallocatealpha($img, 0, 0, 0, 127);
imagefilledrectangle($img, 0, 0, $sizex, $sizey, $transparent);
imagealphablending($img, true);

$textColor = imagecolorallocate($img, 239, 207, 164);
if ($hasFreeType) {
	imagefttext($img, $size, 0, $x, $y, $textColor, $fontFile, $text);
} else {
	imagestring($img, 5, $x, 6, $text, $textColor);
}

header('Content-type: image/png');
imagepng($img);
imagedestroy($img);
?>
