<?php

namespace App\Support;

class Phone
{
    public const PATTERN = '/^\+[1-9]\d{7,14}$/';

    /** Turns 010 1234 5678 and 00201012345678 into +201012345678. */
    public static function normalize(?string $phone): ?string
    {
        if ($phone === null || $phone === '') {
            return null;
        }
        $phone = strtr($phone, array_combine(['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'], range(0, 9)));
        $phone = preg_replace('/[^\d+]/', '', $phone);

        return match (true) {
            str_starts_with($phone, '+') => $phone,
            str_starts_with($phone, '00') => '+'.substr($phone, 2),
            (bool) preg_match('/^01\d{9}$/', $phone) => '+2'.$phone,
            default => $phone,
        };
    }
}
