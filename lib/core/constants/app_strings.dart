/// All hardcoded strings in one place.
/// When we add full i18n, replace usages with AppLocalizations.of(context).
class AppStrings {
  AppStrings._();

  // ── App ───────────────────────────────────────────────
  static const appName        = 'Share Drive';
  static const appTagline     = 'Your ride, your way';

  // ── Auth ──────────────────────────────────────────────
  static const welcomeBack        = 'Welcome back';
  static const signInToContinue   = 'Sign in to continue';
  static const createAccount      = 'Create Account';
  static const joinToday          = 'Join Share Drive today';
  static const email              = 'Email';
  static const emailHint          = 'you@example.com';
  static const password           = 'Password';
  static const confirmPassword    = 'Confirm Password';
  static const fullName           = 'Full Name';
  static const fullNameHint       = 'Ahmed Mohamed';
  static const phoneNumber        = 'Phone Number';
  static const phoneHint          = '01xxxxxxxxx';
  static const signIn             = 'Sign In';
  static const signUp             = 'Create Account';
  static const signOut            = 'Sign Out';
  static const signOutConfirm     = 'Are you sure you want to sign out?';
  static const alreadyHaveAccount = 'Already have an account? Sign In';
  static const dontHaveAccount    = "Don't have an account?";
  static const termsNote          = 'By continuing you agree to our Terms & Privacy Policy';
  static const minPasswordLength  = 'Min 6 characters';
  static const invalidEmail       = 'Enter a valid email';
  static const passwordMismatch   = 'Passwords do not match';
  static const fillAllFields      = 'Please fill in all fields';
  static const invalidCredentials = 'Invalid credentials';

  // ── Role Selection ────────────────────────────────────
  static const howWillYouUse    = 'How will you\nuse Share Drive?';
  static const chooseRoleNote   = 'Choose your role. You can change this later.';
  static const passenger        = 'Passenger';
  static const driver           = 'Driver';
  static const passengerDesc    = 'Book rides instantly and travel with ease';
  static const driverDesc       = 'Accept ride requests and earn money on your own schedule';
  static const continueBtn      = 'Continue';
  static const switchRoleNote   = 'You can always switch roles from your profile';

  // ── KYC ──────────────────────────────────────────────
  static const driverVerification    = 'Driver Verification';
  static const identityVerification  = 'Identity Verification';
  static const verifyIdentity        = 'Verify your identity';
  static const kycDriverDesc         = 'We need a few documents to activate your driver account.';
  static const kycPassengerDesc      = 'We need to verify your identity to keep rides safe.';
  static const nationalId            = 'National ID';
  static const nationalIdSub         = 'Front and back photo';
  static const driversLicense        = "Driver's License";
  static const driversLicenseSub     = 'Valid license required';
  static const vehicleModel          = 'Vehicle Model';
  static const vehicleModelHint      = 'e.g. Toyota Corolla 2021';
  static const licensePlate          = 'License Plate';
  static const licensePlateHint      = 'e.g. أ ب ج 1234';
  static const submitVerification    = 'Submit for Verification';
  static const verificationPending   = 'Verification in Progress';
  static const verificationPendingDesc = 'We are reviewing your documents.\nThis usually takes less than a minute.';
  static const encryptionNote        = 'Your documents are encrypted and only used for verification.';
  static const upload                = 'Upload';
  static const uploaded              = 'Uploaded ✓';

  // ── Passenger Home ────────────────────────────────────
  static const whereTo              = 'Where to?';
  static const requestRide          = 'Request a Ride';
  static const allTransportOptions  = 'All Transport Options';
  static const home                 = 'Home';
  static const work                 = 'Work';
  static const saved                = 'Saved';

  // ── Request Ride ──────────────────────────────────────
  static const requestARide         = 'Request a Ride';
  static const pickupLocation       = 'Pickup Location';
  static const selectPickup         = 'Select pickup point';
  static const destination          = 'Destination';
  static const whereAreYouGoing     = 'Where are you going?';
  static const estimatedFare        = 'Estimated Fare';
  static const cashPayment          = 'Cash payment';
  static const confirmRide          = 'Confirm Ride';
  static const searchLocation       = 'Search location...';

  // ── Waiting ───────────────────────────────────────────
  static const findingDriver        = 'Finding your driver';
  static const searchingDrivers     = 'Searching nearby drivers...';
  static const cancelRide           = 'Cancel Ride';
  static const noCancelFee          = 'No cancellation fee within the first 2 minutes';

  // ── Driver Home ───────────────────────────────────────
  static const online               = 'Online';
  static const offline              = 'Offline';
  static const youAreOffline        = 'You are offline';
  static const goOnlineNote         = 'Go online to start receiving ride requests';
  static const viewRideRequests     = 'View Ride Requests';
  static const todayTrips           = 'Today';
  static const earned               = 'Earned';
  static const rating               = 'Rating';

  // ── Ride Requests ─────────────────────────────────────
  static const rideRequests         = 'Ride Requests';
  static const noRequestsYet        = 'No requests yet';
  static const noRequestsDesc       = 'Ride requests from passengers\nwill appear here.';
  static const accept               = 'Accept';
  static const decline              = 'Decline';
  static const acceptThisRide       = 'Accept this ride?';

  // ── Active Trip ───────────────────────────────────────
  static const tripProgress         = 'Trip Progress';
  static const arrivedAtPickup      = "I've Arrived at Pickup";
  static const startTrip            = 'Start Trip';
  static const completeTrip         = 'Complete Trip';
  static const emergencySos         = 'Emergency SOS';
  static const chat                 = 'Chat';

  // ── Trip Completed ────────────────────────────────────
  static const tripCompleted        = 'Trip Completed!';
  static const tripCompletedDriver  = 'Great job! Your earnings have been recorded.';
  static const tripCompletedPass    = 'You have arrived at your destination.';
  static const rateYourDriver       = 'Rate Your Driver';
  static const backToHome           = 'Back to Home';
  static const backToDashboard      = 'Back to Dashboard';
  static const totalFare            = 'Total Fare';
  static const distance             = 'Distance';
  static const duration             = 'Duration';
  static const pickup               = 'Pickup';

  // ── Rating ────────────────────────────────────────────
  static const rateYourRide         = 'Rate Your Ride';
  static const howWasYourTrip       = 'How was your trip?';
  static const submitRating         = 'Submit Rating';
  static const addComment           = 'Add a comment (optional)';
  static const addCommentHint       = 'Tell us more about your experience...';
  static const skip                 = 'Skip';
  static const thanksForRating      = 'Thanks for rating!';
  static const feedbackHelps        = 'Your feedback helps us improve.';

  // ── Transport Hub ─────────────────────────────────────
  static const transport            = 'Transport';
  static const chooseHowToTravel    = 'Choose how you want to travel';
  static const carRide              = 'Car Ride';
  static const carRideDesc          = 'On-demand rides';
  static const bus                  = 'Bus';
  static const busDesc              = 'Scheduled routes';
  static const scooter              = 'Scooter';
  static const scooterDesc          = 'Rent & ride';
  static const carpool              = 'Carpool';
  static const carpoolDesc          = 'Share a ride';
  static const recentTrips          = 'Recent Trips';

  // ── Wallet ────────────────────────────────────────────
  static const wallet               = 'My Wallet';
  static const availableBalance     = 'Available Balance';
  static const topUp                = 'Top Up';
  static const history              = 'History';
  static const transfer             = 'Transfer';
  static const recentTransactions   = 'Recent Transactions';
  static const noTransactions       = 'No transactions yet';
  static const noTransactionsDesc   = 'Your transaction history will appear here';
  static const topUpWallet          = 'Top Up Wallet';
  static const quickSelect          = 'Quick Select';
  static const customAmount         = 'Or enter custom amount (EGP)';
  static const addAmount            = 'Add {amount} EGP';
  static const selectAmount         = 'Select Amount';
  static const comingSoon           = 'Coming soon!';

  // ── Notifications ─────────────────────────────────────
  static const notifications        = 'Notifications';
  static const markAllRead          = 'Mark all read';
  static const noNotifications      = 'No notifications';
  static const allCaughtUp          = 'You are all caught up!';

  // ── Profile ───────────────────────────────────────────
  static const profile              = 'Profile';
  static const account              = 'Account';
  static const settings             = 'Settings';
  static const vehicle              = 'Vehicle';
  static const myVehicle            = 'My Vehicle';
  static const language             = 'Language';
  static const english              = 'English';
  static const helpSupport          = 'Help & Support';
  static const privacyPolicy        = 'Privacy Policy';
  static const notSet               = 'Not set';
  static const cancel               = 'Cancel';

  // ── Errors ────────────────────────────────────────────
  static const somethingWentWrong   = 'Something went wrong. Please try again.';
  static const noInternetConnection = 'No internet connection.';
  static const sessionExpired       = 'Session expired. Please sign in again.';
  static const routeNotFound        = 'Route not found';

  // ── Units ─────────────────────────────────────────────
  static const egp  = 'EGP';
  static const km   = 'km';
  static const min  = 'min';
  static const perMin = '/min';
}
