/// Names of the driver pages.
abstract final class DriverRoutes {
  // Introduction, documents and password pages
  static const onboarding1 = '/driver/onboarding-1';
  static const onboarding2 = '/driver/onboarding-2';
  static const onboarding3 = '/driver/onboarding-3';
  static const locationPerm = '/driver/location-perm';
  static const documents = '/driver/documents';
  static const docUpload = '/driver/doc-upload';
  static const pending = '/driver/pending';
  static const rejected = '/driver/rejected';
  static const approved = '/driver/approved';
  static const forgotPassword = '/driver/forgot-password';
  static const otp = '/driver/otp';
  static const newPassword = '/driver/new-password';

  // Home, nearby requests and busy areas
  static const home = '/driver/home';
  static const homeOffline = '/driver/home-offline';
  static const noRequests = '/driver/no-requests';
  static const requests = '/driver/requests';
  static const demand = '/driver/demand';

  // From a new request to the end of the trip
  static const requestAlert = '/driver/request-alert';
  static const requestDetails = '/driver/request-details';
  static const passenger = '/driver/passenger';
  static const reject = '/driver/reject';
  static const missed = '/driver/missed';
  static const accepted = '/driver/accepted';
  static const toPickup = '/driver/to-pickup';
  static const arrived = '/driver/arrived';
  static const noShow = '/driver/no-show';
  static const boarding = '/driver/boarding';
  static const activeTrip = '/driver/active-trip';
  static const endTrip = '/driver/end-trip';
  static const tripDone = '/driver/trip-done';
  static const tripEarnings = '/driver/trip-earnings';
  static const ratePassenger = '/driver/rate-passenger';
  static const cancelTrip = '/driver/cancel-trip';
  static const tripCancelled = '/driver/trip-cancelled';
  static const chat = '/driver/chat';

  // Past, active and booked trips
  static const tripsActive = '/driver/trips-active';
  static const tripsUpcoming = '/driver/trips-upcoming';
  static const tripsCompleted = '/driver/trips-completed';
  static const tripsCancelled = '/driver/trips-cancelled';
  static const tripDetails = '/driver/trip-details';
  static const tripUpcomingDetails = '/driver/trip-upcoming-details';
  static const tripCancelledDetails = '/driver/trip-cancelled-details';
  static const receipt = '/driver/receipt';
  static const tripFilter = '/driver/trip-filter';
  static const tripDate = '/driver/trip-date';
  static const tripsEmpty = '/driver/trips-empty';

  // Earnings, wallet and withdrawals
  static const earnings = '/driver/earnings';
  static const earnDaily = '/driver/earn-daily';
  static const earnWeekly = '/driver/earn-weekly';
  static const earnMonthly = '/driver/earn-monthly';
  static const tripBreakdown = '/driver/trip-breakdown';
  static const commission = '/driver/commission';
  static const wallet = '/driver/wallet';
  static const transactions = '/driver/transactions';
  static const transaction = '/driver/transaction';
  static const withdraw = '/driver/withdraw';
  static const withdrawConfirm = '/driver/withdraw-confirm';
  static const withdrawSuccess = '/driver/withdraw-success';
  static const withdrawFailed = '/driver/withdraw-failed';
  static const withdrawals = '/driver/withdrawals';
  static const bank = '/driver/bank';
  static const bankAdd = '/driver/bank-add';

  // Profile, vehicle and ratings
  static const profile = '/driver/profile';
  static const personal = '/driver/personal';
  static const editProfile = '/driver/edit-profile';
  static const photo = '/driver/photo';
  static const verification = '/driver/verification';
  static const vehicle = '/driver/vehicle';
  static const vehicleEdit = '/driver/vehicle-edit';
  static const vehiclePhotos = '/driver/vehicle-photos';
  static const vehicleAccess = '/driver/vehicle-access';
  static const wheelchair = '/driver/wheelchair';
  static const registration = '/driver/registration';
  static const ratings = '/driver/ratings';
  static const review = '/driver/review';
  static const ratingTips = '/driver/rating-tips';

  // Settings of the driver app
  static const settings = '/driver/settings';
  static const setAccount = '/driver/set-account';
  static const changePhone = '/driver/change-phone';
  static const phoneCode = '/driver/phone-code';
  static const changeEmail = '/driver/change-email';
  static const changePassword = '/driver/change-password';
  static const saved = '/driver/saved';
  static const setVehicle = '/driver/set-vehicle';
  static const setDrive = '/driver/set-drive';
  static const setNav = '/driver/set-nav';
  static const setHours = '/driver/set-hours';
  static const setPay = '/driver/set-pay';
  static const setMaint = '/driver/set-maint';
  static const setNotif = '/driver/set-notif';
  static const setPrivacy = '/driver/set-privacy';
  static const twoFactor = '/driver/two-factor';
  static const sessions = '/driver/sessions';
  static const locationSettings = '/driver/location-settings';
  static const language = '/driver/language';
  static const logout = '/driver/logout';
  static const deactivate = '/driver/deactivate';
  static const paused = '/driver/paused';
  static const delete = '/driver/delete';
  static const deleteConfirm = '/driver/delete-confirm';

  // Help, reports and legal pages
  static const help = '/driver/help';
  static const faq = '/driver/faq';
  static const support = '/driver/support';
  static const reportProblem = '/driver/report-problem';
  static const reportPassenger = '/driver/report-passenger';
  static const reportSent = '/driver/report-sent';
  static const safetyGuide = '/driver/safety-guide';
  static const legal = '/driver/legal';
  static const terms = '/driver/terms';
  static const privacyPolicy = '/driver/privacy-policy';
  static const agreement = '/driver/agreement';
  static const about = '/driver/about';

  // Notifications
  static const notifications = '/driver/notifications';
  static const notifDetail = '/driver/notif-detail';
  static const notifEmpty = '/driver/notif-empty';

  // Safety, SOS and emergency contacts
  static const safety = '/driver/safety';
  static const sos = '/driver/sos';
  static const sosSent = '/driver/sos-sent';
  static const contacts = '/driver/contacts';
  static const contactAdd = '/driver/contact-add';
  static const shareTrip = '/driver/share-trip';
  static const incident = '/driver/incident';
  static const accident = '/driver/accident';
  static const passengerConcern = '/driver/passenger-concern';

  // Pages for problems and waiting
  static const offline = '/driver/offline';
  static const gpsOff = '/driver/gps-off';
  static const loading = '/driver/loading';
  static const error = '/driver/error';
  static const suspended = '/driver/suspended';
  static const maintenance = '/driver/maintenance';
  static const update = '/driver/update';

  /// Pages shown as a sheet over another page. They fade in.
  static const sheets = {
    reject,
    missed,
    noShow,
    endTrip,
    tripFilter,
    withdrawConfirm,
    saved,
    logout,
    deleteConfirm,
  };

  static const all = [
    onboarding1,
    onboarding2,
    onboarding3,
    locationPerm,
    documents,
    docUpload,
    pending,
    rejected,
    approved,
    forgotPassword,
    otp,
    newPassword,
    home,
    homeOffline,
    noRequests,
    requests,
    demand,
    requestAlert,
    requestDetails,
    passenger,
    reject,
    missed,
    accepted,
    toPickup,
    arrived,
    noShow,
    boarding,
    activeTrip,
    endTrip,
    tripDone,
    tripEarnings,
    ratePassenger,
    cancelTrip,
    tripCancelled,
    chat,
    tripsActive,
    tripsUpcoming,
    tripsCompleted,
    tripsCancelled,
    tripDetails,
    tripUpcomingDetails,
    tripCancelledDetails,
    receipt,
    tripFilter,
    tripDate,
    tripsEmpty,
    earnings,
    earnDaily,
    earnWeekly,
    earnMonthly,
    tripBreakdown,
    commission,
    wallet,
    transactions,
    transaction,
    withdraw,
    withdrawConfirm,
    withdrawSuccess,
    withdrawFailed,
    withdrawals,
    bank,
    bankAdd,
    profile,
    personal,
    editProfile,
    photo,
    verification,
    vehicle,
    vehicleEdit,
    vehiclePhotos,
    vehicleAccess,
    wheelchair,
    registration,
    ratings,
    review,
    ratingTips,
    settings,
    setAccount,
    changePhone,
    phoneCode,
    changeEmail,
    changePassword,
    saved,
    setVehicle,
    setDrive,
    setNav,
    setHours,
    setPay,
    setMaint,
    setNotif,
    setPrivacy,
    twoFactor,
    sessions,
    locationSettings,
    language,
    logout,
    deactivate,
    paused,
    delete,
    deleteConfirm,
    help,
    faq,
    support,
    reportProblem,
    reportPassenger,
    reportSent,
    safetyGuide,
    legal,
    terms,
    privacyPolicy,
    agreement,
    about,
    notifications,
    notifDetail,
    notifEmpty,
    safety,
    sos,
    sosSent,
    contacts,
    contactAdd,
    shareTrip,
    incident,
    accident,
    passengerConcern,
    offline,
    gpsOff,
    loading,
    error,
    suspended,
    maintenance,
    update,
  ];
}
