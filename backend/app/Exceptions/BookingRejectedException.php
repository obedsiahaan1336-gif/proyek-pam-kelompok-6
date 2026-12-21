<?php
namespace App\Exceptions;

use Exception;

/** Penolakan bisnis booking (kuota penuh, hari tidak cocok, dst). */
class BookingRejectedException extends Exception
{
    public function __construct(string $message, public int $status = 400)
    {
        parent::__construct($message);
    }
}
