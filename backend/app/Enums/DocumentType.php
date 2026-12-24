<?php

namespace App\Enums;

/** Values of documents.type. */
enum DocumentType: string
{
    case NationalId = 'national_id';
    case DrivingLicense = 'driving_license';
    case CriminalRecord = 'criminal_record';
    case ProfilePhoto = 'profile_photo';
    case VehicleRegistration = 'vehicle_registration';
    case RampInspection = 'ramp_inspection';
    case Insurance = 'insurance';
}
