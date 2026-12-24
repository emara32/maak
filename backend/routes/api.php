<?php

use App\Http\Controllers\Api\AccountController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CatalogController;
use App\Http\Controllers\Api\Driver;
use App\Http\Controllers\Api\FileController;
use App\Http\Controllers\Api\MessageController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\PassengerController;
use App\Http\Controllers\Api\RatingController;
use App\Http\Controllers\Api\SosController;
use App\Http\Controllers\Api\Staff;
use App\Http\Controllers\Api\TicketController;
use App\Http\Controllers\Api\TripController;
use App\Http\Controllers\Api\TripShareController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    // Open to everyone
    Route::get('catalog', [CatalogController::class, 'index']);
    Route::get('faqs', [CatalogController::class, 'faqs']);
    Route::get('safety-guides', [CatalogController::class, 'safetyGuides']);
    Route::get('version', [CatalogController::class, 'version']);
    Route::get('legal/{type}', [CatalogController::class, 'legal'])->whereIn('type', ['terms', 'privacy', 'driver_agreement']);
    Route::get('shared/{token}', [TripShareController::class, 'show'])->middleware('throttle:60,1');

    Route::prefix('auth')->middleware('throttle:auth')->group(function () {
        Route::post('register', [AuthController::class, 'register']);
        Route::post('login', [AuthController::class, 'login']);
        Route::post('google', [AuthController::class, 'google']);
        Route::post('two-factor', [AuthController::class, 'twoFactor']);
        Route::post('forgot-password', [AuthController::class, 'forgotPassword']);
        Route::post('reset-password', [AuthController::class, 'resetPassword']);
    });

    Route::middleware(['auth:sanctum', 'account', 'throttle:api'])->group(function () {
        Route::post('auth/logout', [AuthController::class, 'logout']);
        Route::post('legal/{document}/accept', [CatalogController::class, 'acceptLegal'])->whereNumber('document');

        // My account
        Route::prefix('me')->controller(AccountController::class)->group(function () {
            Route::get('/', 'show');
            Route::patch('/', 'update');
            Route::delete('/', 'delete');
            Route::post('avatar', 'avatar');
            Route::put('password', 'password');
            Route::post('code', 'sendCode');
            Route::post('code/confirm', 'confirmCode');
            Route::match(['get', 'patch'], 'settings', 'settings');
            Route::match(['get', 'put'], 'notification-preferences', 'notificationPreferences');
            Route::post('two-factor', 'startTwoFactor');
            Route::post('two-factor/confirm', 'confirmTwoFactor');
            Route::delete('two-factor', 'stopTwoFactor');
            Route::get('devices', 'devices');
            Route::patch('devices/current', 'updateDevice');
            Route::delete('devices/others', 'signOutOtherDevices');
            Route::delete('devices/{device}', 'signOutDevice')->whereNumber('device');
            Route::post('pause', 'pause');
            Route::post('resume', 'resume');
            Route::get('data', 'export')->middleware('throttle:5,60');
        });
        Route::prefix('me')->controller(PassengerController::class)->group(function () {
            Route::match(['get', 'put'], 'accessibility', 'profile');
            Route::get('places', 'places');
            Route::get('places/recent', 'recentPlaces');
            Route::post('places', 'savePlace');
            Route::patch('places/{place}', 'savePlace')->whereNumber('place');
            Route::delete('places/{place}', 'deletePlace')->whereNumber('place');
            Route::get('contacts', 'contacts');
            Route::post('contacts', 'saveContact');
            Route::patch('contacts/{contact}', 'saveContact')->whereNumber('contact');
            Route::delete('contacts/{contact}', 'deleteContact')->whereNumber('contact');
            Route::get('payment-methods', 'paymentMethods');
            Route::post('payment-methods', 'addPaymentMethod');
            Route::put('payment-methods/{method}/default', 'defaultPaymentMethod')->whereNumber('method');
            Route::delete('payment-methods/{method}', 'deletePaymentMethod')->whereNumber('method');
            Route::get('caregivers', 'caregivers');
            Route::post('caregivers', 'inviteCaregiver')->middleware('throttle:10,60');
            Route::patch('caregivers/{link}', 'updateCaregiver');
            Route::delete('caregivers/{link}', 'removeCaregiver');
        });
        Route::controller(PassengerController::class)->group(function () {
            Route::match(['get', 'put'], 'passengers/{passenger}/accessibility', 'profile');
            Route::get('passengers/{passenger}/contacts', 'contacts');
        });

        Route::get('notifications', [NotificationController::class, 'index']);
        Route::post('notifications/read', [NotificationController::class, 'readAll']);
        Route::post('notifications/{id}/read', [NotificationController::class, 'read']);

        // Trips of the passenger or caregiver
        Route::post('trips/estimate', [TripController::class, 'estimate']);
        Route::post('trips', [TripController::class, 'store'])->middleware('account:active');
        Route::get('trips', [TripController::class, 'index']);
        Route::get('trips/current', [TripController::class, 'current']);
        Route::get('trips/{trip}', [TripController::class, 'show']);
        Route::post('trips/{trip}/cancel', [TripController::class, 'cancel']);
        Route::get('trips/{trip}/receipt', [TripController::class, 'receipt']);
        Route::post('trips/{trip}/pay', [TripController::class, 'pay']);
        Route::post('trips/{trip}/tip', [TripController::class, 'tip']);
        Route::post('trips/{trip}/rating', [RatingController::class, 'store']);
        Route::post('trips/{trip}/shares', [TripShareController::class, 'store']);
        Route::delete('trips/{trip}/shares/{share}', [TripShareController::class, 'stop'])->whereNumber('share');
        Route::get('trips/{trip}/messages', [MessageController::class, 'tripIndex']);
        Route::post('trips/{trip}/messages', [MessageController::class, 'tripStore']);

        // Safety and support
        Route::post('sos', [SosController::class, 'store'])->withoutMiddleware('throttle:api');
        Route::get('sos/{alert}', [SosController::class, 'show']);
        Route::post('sos/{alert}/safe', [SosController::class, 'safe']);
        Route::get('tickets', [TicketController::class, 'index']);
        Route::post('tickets', [TicketController::class, 'store']);
        Route::get('tickets/{ticket}', [TicketController::class, 'show']);
        Route::get('tickets/{ticket}/messages', [MessageController::class, 'ticketIndex']);
        Route::post('tickets/{ticket}/messages', [MessageController::class, 'ticketStore']);

        // Private files
        Route::get('files/documents/{document}/{side}', [FileController::class, 'document'])->whereIn('side', ['front', 'back'])->name('files.document');
        Route::get('files/vehicle-photos/{photo}', [FileController::class, 'vehiclePhoto'])->name('files.vehicle-photo');
        Route::get('files/attachments/{attachment}', [FileController::class, 'attachment'])->name('files.attachment');

        // Drivers
        Route::post('driver', [Driver\ProfileController::class, 'store']);
        Route::prefix('driver')->middleware('driver')->group(function () {
            Route::controller(Driver\ProfileController::class)->group(function () {
                Route::get('/', 'show');
                Route::patch('/', 'update');
                Route::post('submit', 'submit');
                Route::post('training/finish', 'finishTraining');
                Route::match(['get', 'patch'], 'settings', 'settings');
                Route::match(['get', 'put'], 'hours', 'hours');
                Route::put('areas', 'areas');
                Route::get('demand', 'demand');
            });
            Route::controller(Driver\VehicleController::class)->group(function () {
                Route::get('vehicles', 'index');
                Route::post('vehicles', 'store');
                Route::patch('vehicles/{vehicle}', 'update')->whereNumber('vehicle');
                Route::put('vehicles/{vehicle}/active', 'activate')->whereNumber('vehicle');
                Route::patch('vehicles/{vehicle}/features/{feature}', 'feature')->whereNumber('vehicle');
                Route::post('vehicles/{vehicle}/photos', 'photo')->whereNumber('vehicle');
                Route::get('vehicles/{vehicle}/services', 'services')->whereNumber('vehicle');
                Route::post('vehicles/{vehicle}/services', 'saveService')->whereNumber('vehicle');
                Route::patch('vehicles/{vehicle}/services/{service}', 'saveService')->whereNumber(['vehicle', 'service']);
                Route::delete('vehicles/{vehicle}/services/{service}', 'deleteService')->whereNumber(['vehicle', 'service']);
                Route::get('documents', 'documents');
                Route::post('documents', 'uploadDocument');
            });
            Route::controller(Driver\TripController::class)->group(function () {
                Route::put('online', 'online')->middleware('account:active');
                Route::post('location', 'location');
                Route::get('offer', 'offer');
                Route::post('offers/{offer}/accept', 'accept')->whereNumber('offer')->middleware('account:active');
                Route::post('offers/{offer}/decline', 'decline')->whereNumber('offer');
                Route::get('trips', 'index');
                Route::get('trips/current', 'current');
                Route::post('trips/{trip}/arrive', 'arrive');
                Route::post('trips/{trip}/board', 'board');
                Route::post('trips/{trip}/checks', 'check');
                Route::post('trips/{trip}/start', 'start');
                Route::post('trips/{trip}/complete', 'complete');
                Route::post('trips/{trip}/cash-received', 'cashReceived');
                Route::post('trips/{trip}/cancel', 'cancel');
                Route::get('booked', 'openBooked');
                Route::post('booked/{trip}/claim', 'claimBooked')->middleware('account:active');
                Route::post('booked/{trip}/release', 'releaseBooked');
                Route::put('booked/{trip}/reminder', 'remindBooked');
            });
            Route::controller(Driver\MoneyController::class)->group(function () {
                Route::get('earnings', 'earnings');
                Route::get('wallet', 'wallet');
                Route::get('payout-accounts', 'accounts');
                Route::post('payout-accounts', 'addAccount');
                Route::put('payout-accounts/{account}/main', 'mainAccount')->whereNumber('account');
                Route::delete('payout-accounts/{account}', 'removeAccount')->whereNumber('account');
                Route::get('payouts', 'payouts');
                Route::post('payouts', 'withdraw')->middleware('account:active');
            });
            Route::get('ratings', [Driver\RatingController::class, 'index']);
            Route::post('ratings/{rating}/reply', [Driver\RatingController::class, 'reply'])->whereNumber('rating');
        });

        // Staff
        Route::prefix('staff')->group(function () {
            Route::get('summary', [Staff\DeskController::class, 'summary'])->middleware('staff');
            Route::controller(Staff\ReviewController::class)->middleware('staff:reviewer')->group(function () {
                Route::get('drivers', 'drivers');
                Route::get('drivers/{driver}', 'showDriver');
                Route::post('drivers/{driver}/status', 'setDriver');
                Route::get('documents', 'documents');
                Route::post('documents/{document}/review', 'setDocument');
                Route::post('vehicles/{vehicle}/review', 'setVehicle');
            });
            Route::post('payout-accounts/{account}/review', [Staff\ReviewController::class, 'setPayoutAccount'])->middleware('staff:finance');
            Route::controller(Staff\DeskController::class)->group(function () {
                Route::get('sos', 'sos')->middleware('staff:safety,support');
                Route::post('sos/{alert}/status', 'setSos')->middleware('staff:safety,support');
                Route::get('tickets', 'tickets')->middleware('staff:support,safety');
                Route::patch('tickets/{ticket}', 'setTicket')->middleware('staff:support,safety');
                Route::get('payouts', 'payouts')->middleware('staff:finance');
                Route::post('payouts/{payout}/status', 'setPayout')->middleware('staff:finance');
                Route::post('payments/{payment}/refund', 'refund')->middleware('staff:finance');
                Route::post('users/{user}/status', 'setUser')->middleware('staff:safety');
                Route::get('settings', 'settings')->middleware('staff:admin');
                Route::put('settings/{setting}', 'setSetting')->middleware('staff:admin');
            });
        });
    });
});
