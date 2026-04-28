// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Food Delivery';

  @override
  String get hello => 'Hello';

  @override
  String get welcomeTo => 'Welcome to,';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get phoneHint => 'Enter your mobile number';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInButton => 'Sign In';

  @override
  String get signInMobile => 'Sign in with Mobile';

  @override
  String get noAccount => 'Don\'t have an account? Sign Up';

  @override
  String get errorEmptyPhone => 'Please enter your Mobile Number';

  @override
  String get errorInvalidPhone => 'Please enter a valid 10-digit number';

  @override
  String get errorEmptyPassword => 'Please enter your password';

  @override
  String get errorPasswordLength => 'Password must be at least 4 characters';

  @override
  String get errorUserNotFound => 'Cannot Find User Or Invalid Credentials';

  @override
  String get errorLoginFailed => 'Login failed. Please try again.';

  @override
  String get mobileSignInTitle => 'Sign in with Mobile';

  @override
  String get enterOtpTitle => 'Enter OTP';

  @override
  String get whatsYourNameTitle => 'What\'s your name?';

  @override
  String get sendCodeSubtitle => 'We\'ll send a code to your phone';

  @override
  String get failedAccountCreateMsg => 'Failed To Create Account';

  @override
  String get checkSmsSubtitle => 'Check your SMS';

  @override
  String get oneMoreStepSubtitle => 'Just one more step!';

  @override
  String get invalidOTP => 'Invalid OTP';

  @override
  String get cancel => 'Cancel';

  @override
  String get countryCodeLabel => 'Code';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get sendOtpButton => 'Send OTP';

  @override
  String get verifyOtpButton => 'Verify OTP';

  @override
  String get continueButton => 'Continue';

  @override
  String get errorValidMobile => 'Enter valid mobile';

  @override
  String get errorValidOtp => 'Enter 4-digit OTP';

  @override
  String get errorValidName => 'Enter your full name';

  @override
  String otpSentMessage(String mobile) {
    return 'OTP sent to $mobile';
  }

  @override
  String get operationFailed => ' Something Went Wrong Please Try Again!';

  @override
  String get home => 'Home';

  @override
  String get offers => 'Offers';

  @override
  String get orders => 'Orders';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get noLocationSelected => 'No location selected';

  @override
  String get locationUpdateError => 'Location not updated error';

  @override
  String locationUpdated(String address) {
    return 'Location updated: $address';
  }

  @override
  String get confirmLogout => 'Confirm Log Out';

  @override
  String get logoutMessage => 'Are you sure you want to log out?';

  @override
  String get logout => 'Log Out';

  @override
  String get shoppingCart => 'Shopping Cart';

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get continueShopping => 'Continue Shopping';

  @override
  String itemCount(int count) {
    return '$count items';
  }

  @override
  String get totalItemsPrice => 'Total Items Price';

  @override
  String get deliveryFee => 'Delivery Fee';

  @override
  String get payableAmount => 'Payable Amount';

  @override
  String get proceedToCheckout => 'Proceed to Checkout';

  @override
  String get unknown => 'Unknown';

  @override
  String get deliveryDetails => 'Delivery Details';

  @override
  String get noContactInfo => 'No contact info';

  @override
  String get tapToSelectLocation => 'Tap to select a delivery location';

  @override
  String get orderForSomeoneElse => 'Order for someone else';

  @override
  String get recipientNameLabel => 'Recipient Name *';

  @override
  String get recipientPhoneLabel => 'Recipient Phone *';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get phoneRequired => 'Phone number is required';

  @override
  String get instructions => 'Instructions';

  @override
  String get instructionsHint => 'Enter any desired cooking instructions';

  @override
  String get chooseChef => 'Choose a Chef (Optional)';

  @override
  String get tapToSelectChef => 'Tap to select a chef (optional)';

  @override
  String selectedChef(String name) {
    return 'Selected: $name';
  }

  @override
  String get paymentType => 'Payment Type';

  @override
  String get onlinePayment => 'Online Payment';

  @override
  String get onlinePaymentSub => 'UPI, Net Banking, Credit/Debit cards';

  @override
  String get cashOnDelivery => 'Cash on Delivery';

  @override
  String get totalAmount => 'Total Amount';

  @override
  String get orderSuccessTitle => 'Order Placed Successfully!';

  @override
  String get orderSuccessMsg => 'Your order has been confirmed.';

  @override
  String get orderFailedTitle => 'Order Failed';

  @override
  String get connectionErrorTitle => 'Connection Error';

  @override
  String get connectionErrorMsg => 'Could not connect to the server. Please check your internet.';

  @override
  String get retryMsg => 'Retry ';

  @override
  String get selectChef => 'Select a Chef';

  @override
  String get noChefs => 'No active chefs available';

  @override
  String get clearSelection => 'Clear Selection';

  @override
  String get close => 'Close';

  @override
  String get ok => 'OK';

  @override
  String sar(String amount) {
    return 'SAR. $amount';
  }

  @override
  String get user => 'user';

  @override
  String get restaurants => 'Restaurants';

  @override
  String get myOrdersBilling => 'My Orders & Billing';

  @override
  String get myOrdersBillingSub => 'Orders, billing and invoices';

  @override
  String get cart => 'Cart';

  @override
  String get language => 'Language';

  @override
  String get termsConditions => 'Terms and Conditions';

  @override
  String get helpSupport => 'Help and Support';

  @override
  String get contactUs => 'Contact Us';

  @override
  String get rateUs => 'Rate Us';

  @override
  String get orderHistory => 'Order History';

  @override
  String get failedLoadOrders => 'Failed to load orders';

  @override
  String get noOrdersYet => 'No orders yet';

  @override
  String get historyWillAppear => 'Your order history will appear here';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String daysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get statusPlaced => 'order placed';

  @override
  String get statusInProcess => 'order in process';

  @override
  String get statusDelivered => 'delivered';

  @override
  String get statusCancelled => 'cancelled';

  @override
  String get phoneAlreadyExists => 'Phone number already exists';

  @override
  String get emailAlreadyExists => 'Email already exists';

  @override
  String get orderDetails => 'Order Details';

  @override
  String get receiverDetails => 'Receiver Details';

  @override
  String get orderId => 'OrderID';

  @override
  String get orderStatus => 'Order Status';

  @override
  String get otp => 'OTP';

  @override
  String get liveTracking => 'Live Tracking';

  @override
  String get trackRiderLocation => 'Track Rider Location';

  @override
  String get orderDeliveredMsg => 'Order delivered. Thank you for eating with us!';

  @override
  String get chefDetails => 'Chef Details';

  @override
  String get chefName => 'Chef Name';

  @override
  String get contact => 'Contact';

  @override
  String get changeChef => 'Change Chef';

  @override
  String get paymentDetails => 'Payment Details';

  @override
  String get items => 'Items';

  @override
  String get sNo => 'S.No';

  @override
  String get itemName => 'Item Name';

  @override
  String get qty => 'Qty';

  @override
  String get total => 'Total';

  @override
  String get noItemsFound => 'No items found.';

  @override
  String get noAppAvailable => 'No app available for calling';

  @override
  String get videoCall => 'Video Call';

  @override
  String get failedLoadChefs => 'Failed to load chefs';

  @override
  String chefUpdatedSuccess(String name) {
    return 'Chef updated to $name successfully!';
  }

  @override
  String get failedUpdateChef => 'Failed to update chef. Please try again.';

  @override
  String get connectionErrorCheck => 'Connection error. Please check your internet.';

  @override
  String get statusRiderAssigned => 'Rider Assigned';

  @override
  String get statusPicked => 'Picked';

  @override
  String get helpSupportTitle => 'Help & Support';

  @override
  String get supportHeader => 'We\'re Here to Help!';

  @override
  String get supportSubtitle => 'Tell us your issue and we\'ll get back to you as soon as possible.';

  @override
  String get subjectLabel => 'Subject';

  @override
  String get subjectHint => 'Enter a subject';

  @override
  String get messageLabel => 'Your Message';

  @override
  String get messageHint => 'Describe your issue or question...';

  @override
  String get sendMessage => 'Send Message';

  @override
  String get errorSubjectRequired => 'Please enter a subject';

  @override
  String get errorMessageRequired => 'Please write your message';

  @override
  String get errorMessageTooShort => 'Message should be at least 10 characters';

  @override
  String get messageSentSuccess => 'Thank you! Your message has been sent successfully.';

  @override
  String get snackMessageSuccess => 'Message sent successfully!';

  @override
  String get errorFailedSendMessage => 'Failed to send message. Please try again.';

  @override
  String get errorServer => 'Nothing Found In this Section';

  @override
  String get errorNoInternet => 'No internet connection or server unreachable.';

  @override
  String get footerNote => 'We usually reply within a few hours during working days.';

  @override
  String get searchHint => 'Search products & categories...';

  @override
  String get searchInitialText => 'Type to search products or categories';

  @override
  String get noResultsFound => 'No results found';

  @override
  String get searchFailed => 'Search failed Error';

  @override
  String get addedToCart => 'Added to cart';

  @override
  String get unknownProduct => 'Unknown Product';

  @override
  String get unknownCategory => 'Unknown Category';

  @override
  String get category => 'Category';

  @override
  String get add => 'Add';

  @override
  String get openLabel => 'OPEN';

  @override
  String get createAccount => 'Create Account';

  @override
  String get joinToday => 'Join eat.PLUS today!';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'Enter your email';

  @override
  String get errorInvalidEmail => 'Enter valid email';

  @override
  String get errorNameTooShort => 'Name must be at least 3 characters';

  @override
  String get errorValidSaudiMobile => 'Enter a valid 10-digit Saudi mobile number';

  @override
  String get registrationFailed => 'Registration failed. Try again.';

  @override
  String get accountCreatedSuccess => 'Account created successfully!';

  @override
  String get alreadyHaveAccount => 'Already have an account? ';

  @override
  String get topSelling => 'Top Selling';

  @override
  String get address => 'Address';

  @override
  String get onlyOneRestaurantAllowed => 'Cannot Add Item From Different Restaurant, Please Select Item From Same Restaurant !';

  @override
  String get orderCancelledMsg => 'Order cancelled successfully';

  @override
  String get cancelFailedMsg => 'Failed to cancel order';

  @override
  String get cancelOrderBtn => 'Cancel Order';

  @override
  String get no => 'No';

  @override
  String get cancelConfirmMessage => 'Are you sure you want to cancel this order?\nThis action cannot be undone.';

  @override
  String get yesCancel => 'Yes, Cancel';

  @override
  String get cannotPlaceOrderMsg => 'Cannot Proceed , You already have an order in progress';

  @override
  String get signInEmail => 'Sign-In Using Email';

  @override
  String get yourLocation => 'Your Location';

  @override
  String get riderOnTheWay => 'Rider is on the way';

  @override
  String get riderScreenHeader => 'Tracking Order';

  @override
  String get errorEnterFullName => 'Please enter your full name';

  @override
  String get riderName => 'Rider Name';

  @override
  String get pickLocation => 'Pick Location';

  @override
  String get selectThisLocation => 'Select This Location';

  @override
  String get unknownLocation => 'Unknown location';

  @override
  String get failedToGetAddress => 'Failed to get address';

  @override
  String get verifyEmail => 'Verify Email';

  @override
  String get emailSignIn => 'Email Sign In';

  @override
  String get errorEmailOtpRequest => 'Error Unable To Complete Request';

  @override
  String get errorMobileNotFound => 'Mobile Number Not Found, Please Register To Continue';

  @override
  String get errorUserNotFoundRegister => 'Unable To Find User, Register To continue';

  @override
  String get errorEnterOtp => 'Enter 4 digit OTP';

  @override
  String get savedAddress => 'Saved Address';

  @override
  String get addNew => 'Add New';

  @override
  String get noAddressSaved => 'No address saved';

  @override
  String get errorSelectPayment => 'Please select a payment method';

  @override
  String get errorSelectLocation => 'Please select a delivery location to proceed';

  @override
  String get loading => 'Loading...';

  @override
  String sarAmount(Object amount) {
    return 'SAR. $amount';
  }

  @override
  String get subtotal => 'Subtotal';

  @override
  String get vat => 'VAT (15%)';

  @override
  String get orderedAt => 'Ordered At';

  @override
  String get statusPrepared => 'Order Is Prepared';

  @override
  String get preparationStatus => 'Chef Status';

  @override
  String get statusChefAccepted => 'Chef Accepted Order';

  @override
  String get viewInvoice => 'View Invoice';

  @override
  String get invoice => 'Invoice';

  @override
  String get failedLoadInvoice => 'Failed to load invoice';

  @override
  String get noInvoiceAvailable => 'No invoice available';

  @override
  String get orderAgain => 'Order Again';

  @override
  String get loginToSelectLocation => 'Log in to select location';

  @override
  String get loginToCheckout => 'Log in to checkout';

  @override
  String get mustLoginBeforeCheckout => 'You must log in before proceeding to checkout';

  @override
  String get loginNow => 'Log In';

  @override
  String get continueAsBrowse => 'Continue Browsing';

  @override
  String get notLoggedIn => 'Not logged in';

  @override
  String get browseAsGuest => 'Browse without logging in';

  @override
  String get signInProfile => 'Sign in to your account';

  @override
  String get noProfile => 'Please log in to view your profile';

  @override
  String get signIn => 'Sign In';

  @override
  String get logoutConfirmTitle => 'Confirm Logout';

  @override
  String get logoutConfirmMessage => 'Are you sure you want to log out?';

  @override
  String get yes => 'Yes';

  @override
  String get logoutSuccess => 'Logged Out Successfully';

  @override
  String get householdLabel => 'Household';

  @override
  String get restaurantLabel => 'Restaurant';

  @override
  String get searchSectionProducts => 'Products';

  @override
  String get unknownLabel => 'Unknown';

  @override
  String get statusSupplierProcessing => 'Being Processed by Supplier';

  @override
  String get statusSupplierDispatched => 'Dispatched by Supplier';

  @override
  String get food => 'Food';

  @override
  String get essentials => 'Essentials';

  @override
  String get essentialsTagline => 'Shop groceries, electronics & more from local suppliers';

  @override
  String get categories => 'Categories';

  @override
  String get suppliers => 'Suppliers';

  @override
  String get supplierLabel => 'Supplier';

  @override
  String get noSuppliersAvailable => 'No suppliers available at the moment';

  @override
  String get shareYourExperience => 'Share Your Experience';

  @override
  String get helpUsImproveService => 'Help us improve our service';

  @override
  String get overallRating => 'Overall Rating';

  @override
  String get rateItems => 'Rate Items';

  @override
  String get suggestion => 'Suggestion (Optional)';

  @override
  String get shareYourSuggestion => 'Share your suggestions...';

  @override
  String get submitFeedback => 'Submit Feedback';

  @override
  String get feedbackSubmittedSuccess => 'Thank you! Feedback submitted successfully';

  @override
  String get feedbackSubmitFailed => 'Failed to submit feedback';

  @override
  String get pleaseRateOrder => 'Please rate your order';

  @override
  String get feedbackAlreadyProvided => 'Feedback submitted. You can submit again if you\'d like.';

  @override
  String get editFeedback => 'Edit Feedback';

  @override
  String get provideFeedback => 'Provide Feedback';
}
