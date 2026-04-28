import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Food Delivery'**
  String get appTitle;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @welcomeTo.
  ///
  /// In en, this message translates to:
  /// **'Welcome to,'**
  String get welcomeTo;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number'**
  String get phoneHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInButton;

  /// No description provided for @signInMobile.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Mobile'**
  String get signInMobile;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign Up'**
  String get noAccount;

  /// No description provided for @errorEmptyPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter your Mobile Number'**
  String get errorEmptyPhone;

  /// No description provided for @errorInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 10-digit number'**
  String get errorInvalidPhone;

  /// No description provided for @errorEmptyPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get errorEmptyPassword;

  /// No description provided for @errorPasswordLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 4 characters'**
  String get errorPasswordLength;

  /// No description provided for @errorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'Cannot Find User Or Invalid Credentials'**
  String get errorUserNotFound;

  /// No description provided for @errorLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again.'**
  String get errorLoginFailed;

  /// No description provided for @mobileSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Mobile'**
  String get mobileSignInTitle;

  /// No description provided for @enterOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get enterOtpTitle;

  /// No description provided for @whatsYourNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get whatsYourNameTitle;

  /// No description provided for @sendCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a code to your phone'**
  String get sendCodeSubtitle;

  /// No description provided for @failedAccountCreateMsg.
  ///
  /// In en, this message translates to:
  /// **'Failed To Create Account'**
  String get failedAccountCreateMsg;

  /// No description provided for @checkSmsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check your SMS'**
  String get checkSmsSubtitle;

  /// No description provided for @oneMoreStepSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Just one more step!'**
  String get oneMoreStepSubtitle;

  /// No description provided for @invalidOTP.
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP'**
  String get invalidOTP;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @countryCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get countryCodeLabel;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @sendOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtpButton;

  /// No description provided for @verifyOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtpButton;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @errorValidMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter valid mobile'**
  String get errorValidMobile;

  /// No description provided for @errorValidOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter 4-digit OTP'**
  String get errorValidOtp;

  /// No description provided for @errorValidName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get errorValidName;

  /// No description provided for @otpSentMessage.
  ///
  /// In en, this message translates to:
  /// **'OTP sent to {mobile}'**
  String otpSentMessage(String mobile);

  /// No description provided for @operationFailed.
  ///
  /// In en, this message translates to:
  /// **' Something Went Wrong Please Try Again!'**
  String get operationFailed;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @offers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offers;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @noLocationSelected.
  ///
  /// In en, this message translates to:
  /// **'No location selected'**
  String get noLocationSelected;

  /// No description provided for @locationUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Location not updated error'**
  String get locationUpdateError;

  /// No description provided for @locationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Location updated: {address}'**
  String locationUpdated(String address);

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Confirm Log Out'**
  String get confirmLogout;

  /// No description provided for @logoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutMessage;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @shoppingCart.
  ///
  /// In en, this message translates to:
  /// **'Shopping Cart'**
  String get shoppingCart;

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmpty;

  /// No description provided for @continueShopping.
  ///
  /// In en, this message translates to:
  /// **'Continue Shopping'**
  String get continueShopping;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemCount(int count);

  /// No description provided for @totalItemsPrice.
  ///
  /// In en, this message translates to:
  /// **'Total Items Price'**
  String get totalItemsPrice;

  /// No description provided for @deliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery Fee'**
  String get deliveryFee;

  /// No description provided for @payableAmount.
  ///
  /// In en, this message translates to:
  /// **'Payable Amount'**
  String get payableAmount;

  /// No description provided for @proceedToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Checkout'**
  String get proceedToCheckout;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @deliveryDetails.
  ///
  /// In en, this message translates to:
  /// **'Delivery Details'**
  String get deliveryDetails;

  /// No description provided for @noContactInfo.
  ///
  /// In en, this message translates to:
  /// **'No contact info'**
  String get noContactInfo;

  /// No description provided for @tapToSelectLocation.
  ///
  /// In en, this message translates to:
  /// **'Tap to select a delivery location'**
  String get tapToSelectLocation;

  /// No description provided for @orderForSomeoneElse.
  ///
  /// In en, this message translates to:
  /// **'Order for someone else'**
  String get orderForSomeoneElse;

  /// No description provided for @recipientNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipient Name *'**
  String get recipientNameLabel;

  /// No description provided for @recipientPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipient Phone *'**
  String get recipientPhoneLabel;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneRequired;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructions;

  /// No description provided for @instructionsHint.
  ///
  /// In en, this message translates to:
  /// **'Enter any desired cooking instructions'**
  String get instructionsHint;

  /// No description provided for @chooseChef.
  ///
  /// In en, this message translates to:
  /// **'Choose a Chef (Optional)'**
  String get chooseChef;

  /// No description provided for @tapToSelectChef.
  ///
  /// In en, this message translates to:
  /// **'Tap to select a chef (optional)'**
  String get tapToSelectChef;

  /// No description provided for @selectedChef.
  ///
  /// In en, this message translates to:
  /// **'Selected: {name}'**
  String selectedChef(String name);

  /// No description provided for @paymentType.
  ///
  /// In en, this message translates to:
  /// **'Payment Type'**
  String get paymentType;

  /// No description provided for @onlinePayment.
  ///
  /// In en, this message translates to:
  /// **'Online Payment'**
  String get onlinePayment;

  /// No description provided for @onlinePaymentSub.
  ///
  /// In en, this message translates to:
  /// **'UPI, Net Banking, Credit/Debit cards'**
  String get onlinePaymentSub;

  /// No description provided for @cashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery'**
  String get cashOnDelivery;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @orderSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Placed Successfully!'**
  String get orderSuccessTitle;

  /// No description provided for @orderSuccessMsg.
  ///
  /// In en, this message translates to:
  /// **'Your order has been confirmed.'**
  String get orderSuccessMsg;

  /// No description provided for @orderFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Failed'**
  String get orderFailedTitle;

  /// No description provided for @connectionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection Error'**
  String get connectionErrorTitle;

  /// No description provided for @connectionErrorMsg.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the server. Please check your internet.'**
  String get connectionErrorMsg;

  /// No description provided for @retryMsg.
  ///
  /// In en, this message translates to:
  /// **'Retry '**
  String get retryMsg;

  /// No description provided for @selectChef.
  ///
  /// In en, this message translates to:
  /// **'Select a Chef'**
  String get selectChef;

  /// No description provided for @noChefs.
  ///
  /// In en, this message translates to:
  /// **'No active chefs available'**
  String get noChefs;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear Selection'**
  String get clearSelection;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @sar.
  ///
  /// In en, this message translates to:
  /// **'SAR. {amount}'**
  String sar(String amount);

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'user'**
  String get user;

  /// No description provided for @restaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get restaurants;

  /// No description provided for @myOrdersBilling.
  ///
  /// In en, this message translates to:
  /// **'My Orders & Billing'**
  String get myOrdersBilling;

  /// No description provided for @myOrdersBillingSub.
  ///
  /// In en, this message translates to:
  /// **'Orders, billing and invoices'**
  String get myOrdersBillingSub;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @termsConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsConditions;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help and Support'**
  String get helpSupport;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @rateUs.
  ///
  /// In en, this message translates to:
  /// **'Rate Us'**
  String get rateUs;

  /// No description provided for @orderHistory.
  ///
  /// In en, this message translates to:
  /// **'Order History'**
  String get orderHistory;

  /// No description provided for @failedLoadOrders.
  ///
  /// In en, this message translates to:
  /// **'Failed to load orders'**
  String get failedLoadOrders;

  /// No description provided for @noOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrdersYet;

  /// No description provided for @historyWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Your order history will appear here'**
  String get historyWillAppear;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String daysAgo(int count);

  /// No description provided for @statusPlaced.
  ///
  /// In en, this message translates to:
  /// **'order placed'**
  String get statusPlaced;

  /// No description provided for @statusInProcess.
  ///
  /// In en, this message translates to:
  /// **'order in process'**
  String get statusInProcess;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'delivered'**
  String get statusDelivered;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get statusCancelled;

  /// No description provided for @phoneAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Phone number already exists'**
  String get phoneAlreadyExists;

  /// No description provided for @emailAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Email already exists'**
  String get emailAlreadyExists;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetails;

  /// No description provided for @receiverDetails.
  ///
  /// In en, this message translates to:
  /// **'Receiver Details'**
  String get receiverDetails;

  /// No description provided for @orderId.
  ///
  /// In en, this message translates to:
  /// **'OrderID'**
  String get orderId;

  /// No description provided for @orderStatus.
  ///
  /// In en, this message translates to:
  /// **'Order Status'**
  String get orderStatus;

  /// No description provided for @otp.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get otp;

  /// No description provided for @liveTracking.
  ///
  /// In en, this message translates to:
  /// **'Live Tracking'**
  String get liveTracking;

  /// No description provided for @trackRiderLocation.
  ///
  /// In en, this message translates to:
  /// **'Track Rider Location'**
  String get trackRiderLocation;

  /// No description provided for @orderDeliveredMsg.
  ///
  /// In en, this message translates to:
  /// **'Order delivered. Thank you for eating with us!'**
  String get orderDeliveredMsg;

  /// No description provided for @chefDetails.
  ///
  /// In en, this message translates to:
  /// **'Chef Details'**
  String get chefDetails;

  /// No description provided for @chefName.
  ///
  /// In en, this message translates to:
  /// **'Chef Name'**
  String get chefName;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @changeChef.
  ///
  /// In en, this message translates to:
  /// **'Change Chef'**
  String get changeChef;

  /// No description provided for @paymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment Details'**
  String get paymentDetails;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @sNo.
  ///
  /// In en, this message translates to:
  /// **'S.No'**
  String get sNo;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get itemName;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @noItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No items found.'**
  String get noItemsFound;

  /// No description provided for @noAppAvailable.
  ///
  /// In en, this message translates to:
  /// **'No app available for calling'**
  String get noAppAvailable;

  /// No description provided for @videoCall.
  ///
  /// In en, this message translates to:
  /// **'Video Call'**
  String get videoCall;

  /// No description provided for @failedLoadChefs.
  ///
  /// In en, this message translates to:
  /// **'Failed to load chefs'**
  String get failedLoadChefs;

  /// No description provided for @chefUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Chef updated to {name} successfully!'**
  String chefUpdatedSuccess(String name);

  /// No description provided for @failedUpdateChef.
  ///
  /// In en, this message translates to:
  /// **'Failed to update chef. Please try again.'**
  String get failedUpdateChef;

  /// No description provided for @connectionErrorCheck.
  ///
  /// In en, this message translates to:
  /// **'Connection error. Please check your internet.'**
  String get connectionErrorCheck;

  /// No description provided for @statusRiderAssigned.
  ///
  /// In en, this message translates to:
  /// **'Rider Assigned'**
  String get statusRiderAssigned;

  /// No description provided for @statusPicked.
  ///
  /// In en, this message translates to:
  /// **'Picked'**
  String get statusPicked;

  /// No description provided for @helpSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupportTitle;

  /// No description provided for @supportHeader.
  ///
  /// In en, this message translates to:
  /// **'We\'re Here to Help!'**
  String get supportHeader;

  /// No description provided for @supportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us your issue and we\'ll get back to you as soon as possible.'**
  String get supportSubtitle;

  /// No description provided for @subjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subjectLabel;

  /// No description provided for @subjectHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a subject'**
  String get subjectHint;

  /// No description provided for @messageLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Message'**
  String get messageLabel;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your issue or question...'**
  String get messageHint;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send Message'**
  String get sendMessage;

  /// No description provided for @errorSubjectRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a subject'**
  String get errorSubjectRequired;

  /// No description provided for @errorMessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please write your message'**
  String get errorMessageRequired;

  /// No description provided for @errorMessageTooShort.
  ///
  /// In en, this message translates to:
  /// **'Message should be at least 10 characters'**
  String get errorMessageTooShort;

  /// No description provided for @messageSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your message has been sent successfully.'**
  String get messageSentSuccess;

  /// No description provided for @snackMessageSuccess.
  ///
  /// In en, this message translates to:
  /// **'Message sent successfully!'**
  String get snackMessageSuccess;

  /// No description provided for @errorFailedSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to send message. Please try again.'**
  String get errorFailedSendMessage;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Nothing Found In this Section'**
  String get errorServer;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection or server unreachable.'**
  String get errorNoInternet;

  /// No description provided for @footerNote.
  ///
  /// In en, this message translates to:
  /// **'We usually reply within a few hours during working days.'**
  String get footerNote;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search products & categories...'**
  String get searchHint;

  /// No description provided for @searchInitialText.
  ///
  /// In en, this message translates to:
  /// **'Type to search products or categories'**
  String get searchInitialText;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed Error'**
  String get searchFailed;

  /// No description provided for @addedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added to cart'**
  String get addedToCart;

  /// No description provided for @unknownProduct.
  ///
  /// In en, this message translates to:
  /// **'Unknown Product'**
  String get unknownProduct;

  /// No description provided for @unknownCategory.
  ///
  /// In en, this message translates to:
  /// **'Unknown Category'**
  String get unknownCategory;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @openLabel.
  ///
  /// In en, this message translates to:
  /// **'OPEN'**
  String get openLabel;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @joinToday.
  ///
  /// In en, this message translates to:
  /// **'Join eat.PLUS today!'**
  String get joinToday;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get emailHint;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter valid email'**
  String get errorInvalidEmail;

  /// No description provided for @errorNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 3 characters'**
  String get errorNameTooShort;

  /// No description provided for @errorValidSaudiMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit Saudi mobile number'**
  String get errorValidSaudiMobile;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed. Try again.'**
  String get registrationFailed;

  /// No description provided for @accountCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully!'**
  String get accountCreatedSuccess;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @topSelling.
  ///
  /// In en, this message translates to:
  /// **'Top Selling'**
  String get topSelling;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @onlyOneRestaurantAllowed.
  ///
  /// In en, this message translates to:
  /// **'Cannot Add Item From Different Restaurant, Please Select Item From Same Restaurant !'**
  String get onlyOneRestaurantAllowed;

  /// No description provided for @orderCancelledMsg.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled successfully'**
  String get orderCancelledMsg;

  /// No description provided for @cancelFailedMsg.
  ///
  /// In en, this message translates to:
  /// **'Failed to cancel order'**
  String get cancelFailedMsg;

  /// No description provided for @cancelOrderBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get cancelOrderBtn;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @cancelConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this order?\nThis action cannot be undone.'**
  String get cancelConfirmMessage;

  /// No description provided for @yesCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, Cancel'**
  String get yesCancel;

  /// No description provided for @cannotPlaceOrderMsg.
  ///
  /// In en, this message translates to:
  /// **'Cannot Proceed , You already have an order in progress'**
  String get cannotPlaceOrderMsg;

  /// No description provided for @signInEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign-In Using Email'**
  String get signInEmail;

  /// No description provided for @yourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your Location'**
  String get yourLocation;

  /// No description provided for @riderOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Rider is on the way'**
  String get riderOnTheWay;

  /// No description provided for @riderScreenHeader.
  ///
  /// In en, this message translates to:
  /// **'Tracking Order'**
  String get riderScreenHeader;

  /// No description provided for @errorEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get errorEnterFullName;

  /// No description provided for @riderName.
  ///
  /// In en, this message translates to:
  /// **'Rider Name'**
  String get riderName;

  /// No description provided for @pickLocation.
  ///
  /// In en, this message translates to:
  /// **'Pick Location'**
  String get pickLocation;

  /// No description provided for @selectThisLocation.
  ///
  /// In en, this message translates to:
  /// **'Select This Location'**
  String get selectThisLocation;

  /// No description provided for @unknownLocation.
  ///
  /// In en, this message translates to:
  /// **'Unknown location'**
  String get unknownLocation;

  /// No description provided for @failedToGetAddress.
  ///
  /// In en, this message translates to:
  /// **'Failed to get address'**
  String get failedToGetAddress;

  /// No description provided for @verifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get verifyEmail;

  /// No description provided for @emailSignIn.
  ///
  /// In en, this message translates to:
  /// **'Email Sign In'**
  String get emailSignIn;

  /// No description provided for @errorEmailOtpRequest.
  ///
  /// In en, this message translates to:
  /// **'Error Unable To Complete Request'**
  String get errorEmailOtpRequest;

  /// No description provided for @errorMobileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number Not Found, Please Register To Continue'**
  String get errorMobileNotFound;

  /// No description provided for @errorUserNotFoundRegister.
  ///
  /// In en, this message translates to:
  /// **'Unable To Find User, Register To continue'**
  String get errorUserNotFoundRegister;

  /// No description provided for @errorEnterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter 4 digit OTP'**
  String get errorEnterOtp;

  /// No description provided for @savedAddress.
  ///
  /// In en, this message translates to:
  /// **'Saved Address'**
  String get savedAddress;

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'Add New'**
  String get addNew;

  /// No description provided for @noAddressSaved.
  ///
  /// In en, this message translates to:
  /// **'No address saved'**
  String get noAddressSaved;

  /// No description provided for @errorSelectPayment.
  ///
  /// In en, this message translates to:
  /// **'Please select a payment method'**
  String get errorSelectPayment;

  /// No description provided for @errorSelectLocation.
  ///
  /// In en, this message translates to:
  /// **'Please select a delivery location to proceed'**
  String get errorSelectLocation;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @sarAmount.
  ///
  /// In en, this message translates to:
  /// **'SAR. {amount}'**
  String sarAmount(Object amount);

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @vat.
  ///
  /// In en, this message translates to:
  /// **'VAT (15%)'**
  String get vat;

  /// No description provided for @orderedAt.
  ///
  /// In en, this message translates to:
  /// **'Ordered At'**
  String get orderedAt;

  /// No description provided for @statusPrepared.
  ///
  /// In en, this message translates to:
  /// **'Order Is Prepared'**
  String get statusPrepared;

  /// No description provided for @preparationStatus.
  ///
  /// In en, this message translates to:
  /// **'Chef Status'**
  String get preparationStatus;

  /// No description provided for @statusChefAccepted.
  ///
  /// In en, this message translates to:
  /// **'Chef Accepted Order'**
  String get statusChefAccepted;

  /// No description provided for @viewInvoice.
  ///
  /// In en, this message translates to:
  /// **'View Invoice'**
  String get viewInvoice;

  /// No description provided for @invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// No description provided for @failedLoadInvoice.
  ///
  /// In en, this message translates to:
  /// **'Failed to load invoice'**
  String get failedLoadInvoice;

  /// No description provided for @noInvoiceAvailable.
  ///
  /// In en, this message translates to:
  /// **'No invoice available'**
  String get noInvoiceAvailable;

  /// No description provided for @orderAgain.
  ///
  /// In en, this message translates to:
  /// **'Order Again'**
  String get orderAgain;

  /// No description provided for @loginToSelectLocation.
  ///
  /// In en, this message translates to:
  /// **'Log in to select location'**
  String get loginToSelectLocation;

  /// No description provided for @loginToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Log in to checkout'**
  String get loginToCheckout;

  /// No description provided for @mustLoginBeforeCheckout.
  ///
  /// In en, this message translates to:
  /// **'You must log in before proceeding to checkout'**
  String get mustLoginBeforeCheckout;

  /// No description provided for @loginNow.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get loginNow;

  /// No description provided for @continueAsBrowse.
  ///
  /// In en, this message translates to:
  /// **'Continue Browsing'**
  String get continueAsBrowse;

  /// No description provided for @notLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get notLoggedIn;

  /// No description provided for @browseAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Browse without logging in'**
  String get browseAsGuest;

  /// No description provided for @signInProfile.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get signInProfile;

  /// No description provided for @noProfile.
  ///
  /// In en, this message translates to:
  /// **'Please log in to view your profile'**
  String get noProfile;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Logout'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirmMessage;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @logoutSuccess.
  ///
  /// In en, this message translates to:
  /// **'Logged Out Successfully'**
  String get logoutSuccess;

  /// No description provided for @householdLabel.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get householdLabel;

  /// No description provided for @restaurantLabel.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get restaurantLabel;

  /// No description provided for @searchSectionProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get searchSectionProducts;

  /// No description provided for @unknownLabel.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownLabel;

  /// No description provided for @statusSupplierProcessing.
  ///
  /// In en, this message translates to:
  /// **'Being Processed by Supplier'**
  String get statusSupplierProcessing;

  /// No description provided for @statusSupplierDispatched.
  ///
  /// In en, this message translates to:
  /// **'Dispatched by Supplier'**
  String get statusSupplierDispatched;

  /// No description provided for @food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get food;

  /// No description provided for @essentials.
  ///
  /// In en, this message translates to:
  /// **'Essentials'**
  String get essentials;

  /// No description provided for @essentialsTagline.
  ///
  /// In en, this message translates to:
  /// **'Shop groceries, electronics & more from local suppliers'**
  String get essentialsTagline;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @suppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliers;

  /// No description provided for @supplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierLabel;

  /// No description provided for @noSuppliersAvailable.
  ///
  /// In en, this message translates to:
  /// **'No suppliers available at the moment'**
  String get noSuppliersAvailable;

  /// No description provided for @shareYourExperience.
  ///
  /// In en, this message translates to:
  /// **'Share Your Experience'**
  String get shareYourExperience;

  /// No description provided for @helpUsImproveService.
  ///
  /// In en, this message translates to:
  /// **'Help us improve our service'**
  String get helpUsImproveService;

  /// No description provided for @overallRating.
  ///
  /// In en, this message translates to:
  /// **'Overall Rating'**
  String get overallRating;

  /// No description provided for @rateItems.
  ///
  /// In en, this message translates to:
  /// **'Rate Items'**
  String get rateItems;

  /// No description provided for @suggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion (Optional)'**
  String get suggestion;

  /// No description provided for @shareYourSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Share your suggestions...'**
  String get shareYourSuggestion;

  /// No description provided for @submitFeedback.
  ///
  /// In en, this message translates to:
  /// **'Submit Feedback'**
  String get submitFeedback;

  /// No description provided for @feedbackSubmittedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Feedback submitted successfully'**
  String get feedbackSubmittedSuccess;

  /// No description provided for @feedbackSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit feedback'**
  String get feedbackSubmitFailed;

  /// No description provided for @pleaseRateOrder.
  ///
  /// In en, this message translates to:
  /// **'Please rate your order'**
  String get pleaseRateOrder;

  /// No description provided for @feedbackAlreadyProvided.
  ///
  /// In en, this message translates to:
  /// **'Feedback submitted. You can submit again if you\'d like.'**
  String get feedbackAlreadyProvided;

  /// No description provided for @editFeedback.
  ///
  /// In en, this message translates to:
  /// **'Edit Feedback'**
  String get editFeedback;

  /// No description provided for @provideFeedback.
  ///
  /// In en, this message translates to:
  /// **'Provide Feedback'**
  String get provideFeedback;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
