import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // Common
      'app_name': 'Gaming App',
      'loading': 'Loading...',
      'error': 'Error',
      'success': 'Success',
      'cancel': 'Cancel',
      'save': 'Save',
      'delete': 'Delete',
      'edit': 'Edit',
      'done': 'Done',
      'next': 'Next',
      'back': 'Back',
      'confirm': 'Confirm',
      'yes': 'Yes',
      'no': 'No',
      'ok': 'OK',
      
      // Auth
      'sign_in': 'Sign In',
      'sign_up': 'Sign Up',
      'sign_out': 'Sign Out',
      'email': 'Email',
      'password': 'Password',
      'confirm_password': 'Confirm Password',
      'forgot_password': 'Forgot Password?',
      'remember_me': 'Remember Me',
      'create_account': 'Create Account',
      'already_have_account': 'Already have an account?',
      'dont_have_account': 'Don\'t have an account?',
      'trader': 'Trader',
      'seller': 'Seller',
      'register': 'Register',
      'login': 'Login',
      'verification': 'Verification',
      'enter_otp': 'Enter OTP Code',
      'resend_otp': 'Resend OTP',
      'recover_password': 'Recover Password',
      'new_password': 'New Password',
      
      // Navigation
      'home': 'Home',
      'categories': 'Categories',
      'cart': 'Cart',
      'orders': 'Orders',
      'profile': 'Profile',
      'notifications': 'Notifications',
      'messages': 'Messages',
      'favorites': 'Favorites',
      'wallet': 'Wallet',
      'settings': 'Settings',
      'about_us': 'About Us',
      'contact_us': 'Contact Us',
      'terms_and_conditions': 'Terms and Conditions',
      
      // Home
      'featured': 'Featured',
      'popular': 'Popular',
      'recent': 'Recent',
      'see_all': 'See All',
      'see_less': 'See less',
      'search': 'Search',
      'no_results': 'No results found',
      'platforms': 'Platforms',
      'ads': 'Ads',
      'post_new_ad': 'Post a New ad',
      'no_more_ads_to_load': 'No more ads to load',
      'no_ads_available': 'No ads available',
      'search_game_placeholder': 'Search a game or Platform',
      'filter_games': 'Filter Games',
      'apply_filters': 'Apply Filters',
      
      // Products
      'products': 'Products',
      'product_details': 'Product Details',
      'price': 'Price',
      'add_to_cart': 'Add to Cart',
      'buy_now': 'Buy Now',
      'description': 'Description',
      'specifications': 'Specifications',
      'reviews': 'Reviews',
      'add_review': 'Add Review',
      'no_reviews': 'No reviews yet',
      
      // Cart
      'my_cart': 'My Cart',
      'empty_cart': 'Your cart is empty',
      'total': 'Total',
      'subtotal': 'Subtotal',
      'shipping': 'Shipping',
      'checkout': 'Checkout',
      'remove': 'Remove',
      'quantity': 'Quantity',
      
      // Orders
      'my_orders': 'My Orders',
      'order_details': 'Order Details',
      'order_id': 'Order ID',
      'order_date': 'Order Date',
      'order_status': 'Order Status',
      'pending': 'Pending',
      'processing': 'Processing',
      'shipped': 'Shipped',
      'delivered': 'Delivered',
      'cancelled': 'Cancelled',
      
      // Profile
      'my_profile': 'My Profile',
      'edit_profile': 'Edit Profile',
      'change_password': 'Change Password',
      'my_ads': 'My Ads',
      'new_ad': 'New Ad',
      'edit_ad': 'Edit Ad',
      
      // Settings
      'language': 'Language',
      'theme': 'Theme',
      'dark_mode': 'Dark Mode',
      'light_mode': 'Light Mode',
      'system_default': 'System Default',
      'english': 'English',
      'arabic': 'Arabic',
      
      // Actions
      'action': 'Action',
      'view_all': 'View All',
      'add': 'Add',
      'update': 'Update',
      'view': 'View',
      
      // Game Store
      'game_store': 'Game Store',
      'store_details': 'Store Details',
      'all_products': 'All Products',
      'best_selling': 'Best Selling',
      
      // Checkout
      'shipping_information': 'Shipping Information',
      'payment_method': 'Payment Method',
      'confirm_order': 'Confirm Order',
      'address': 'Address',
      'city': 'City',
      'country': 'Country',
      'phone': 'Phone',
      'postal_code': 'Postal Code',
      
      // Success
      'order_placed': 'Order Placed Successfully',
      'thank_you': 'Thank you for your order!',
      
      // Trader
      'dashboard': 'Dashboard',
      'trader_products': 'Products',
      'trader_orders': 'Orders',
      'trader_wallet': 'Wallet',
      'trader_chat': 'Chat',
      'trader_profile': 'Profile',
      'trader_settings': 'Settings',
      'trader_reports': 'Reports',
      'new_product': 'New Product',
      'sales_reports': 'Sales Reports',
      'shipping': 'Shipping',
      
      // General
      'welcome': 'Welcome',
      'goodbye': 'Goodbye',
      'please_wait': 'Please wait...',
      'something_went_wrong': 'Something went wrong',
      'try_again': 'Try Again',
      'no_data': 'No data available',
      'language_theme': 'Language & Theme',
      'manage_account_settings': 'Manage your account settings',
      'logout_confirmation': 'Are you sure you want to logout?',
      
      // Auth messages
      'email_or_phone_required': 'Email or phone number is required',
      'password_required': 'Password is required',
      'invalid_verification_code': 'Invalid verification code. Please try again.',
      'enter_complete_code': 'Please enter the complete 6-digit code',
      'no_account_found': 'No account found with this phone number. Please sign up first.',
      'failed_send_code': 'Failed to send verification code',
      'failed_resend_code': 'Failed to resend code',
      'valid_phone_required': 'Enter a valid international phone number',
      'passwords_not_match': 'Passwords do not match',
      'password_min_length': 'Password must be at least 6 characters',
      'agree_terms': 'Please agree to Terms and Conditions',
      'name': 'Name',
      'phone': 'Phone',
      'phone_number': 'Phone Number',
      'email_or_phone': 'Email or Phone Number',
      'enter_email_or_phone': 'Enter your email or phone number',
      'enter_password': 'Enter your password',
      'enter_phone': 'Enter your phone number',
      'switch_to_otp': 'Sign in with OTP',
      'switch_to_email': 'Sign in with Email/Password',
      'verify_phone': 'Verify Phone Number',
      'otp_sent': 'Verification code sent',
      'resend_in': 'Resend in',
      'seconds': 'seconds',
      
      // Additional common
      'name_required': 'Name is required',
      'email_required': 'Email is required',
      'phone_required': 'Phone is required',
      'city_required': 'City is required',
      'invalid_email': 'Invalid email address',
      'password_too_short': 'Password must be at least 6 characters',
      'agree_terms_conditions': 'I agree to Terms and Conditions',
      'select_role': 'Select Role',
      'user': 'User',
      'join_as_trader': 'Join as trader',
      'switch_to_user': 'Switch to User Panel',
      'join_as_user': 'Join as User',
      'help': 'Help',
      
      // Store/Product
      'store': 'Store',
      'seller_name': 'Seller Name',
      'seller_info': 'Seller Information',
      'all_products': 'All Products',
      'featured_products': 'Featured Products',
      'popular_products': 'Popular Products',
      'recent_products': 'Recent Products',
      'best_selling_products': 'Best Selling Products',
      
      // Cart & Checkout
      'items': 'items',
      'item': 'item',
      'proceed_to_checkout': 'Proceed to Checkout',
      'continue_shopping': 'Continue Shopping',
      'shipping_address': 'Shipping Address',
      'billing_address': 'Billing Address',
      'select_address': 'Select Address',
      'add_new_address': 'Add New Address',
      'payment_details': 'Payment Details',
      'order_summary': 'Order Summary',
      'place_order': 'Place Order',
      
      // Wallet
      'balance': 'Balance',
      'transactions': 'Transactions',
      'add_funds': 'Add Funds',
      'withdraw': 'Withdraw',
      'transaction_history': 'Transaction History',
      'amount': 'Amount',
      'date': 'Date',
      'type': 'Type',
      'status': 'Status',
      'credit': 'Credit',
      'debit': 'Debit',
      
      // Chat/Messages
      'no_messages': 'No messages yet',
      'type_message': 'Type a message...',
      'send': 'Send',
      'online': 'Online',
      'offline': 'Offline',
      'typing': 'typing...',
      'no_chats': 'No chats available',
      'start_conversation': 'Start a conversation',
      
      // Notifications
      'no_notifications': 'No notifications',
      'mark_all_read': 'Mark all as read',
      'clear_all': 'Clear all',
      'notification': 'Notification',
      'notifications': 'Notifications',
      
      // Profile
      'personal_info': 'Personal Information',
      'shipping_info': 'Shipping Information',
      'banking_info': 'Banking Information',
      'region': 'Region',
      'district': 'District',
      'street': 'Street',
      'building_number': 'Building Number',
      'postal_code': 'Postal Code',
      'bank_name': 'Bank Name',
      'account_holder': 'Account Holder',
      'account_number': 'Account Number',
      'iban': 'IBAN',
      'update_profile': 'Update Profile',
      'change_photo': 'Change Photo',
      
      // Ads
      'create_ad': 'Create Ad',
      'edit_ad': 'Edit Ad',
      'ad_title': 'Ad Title',
      'ad_description': 'Description',
      'ad_price': 'Price',
      'ad_category': 'Category',
      'ad_images': 'Images',
      'add_images': 'Add Images',
      'select_category': 'Select Category',
      'select_platform': 'Select Platform',
      'condition': 'Condition',
      'new': 'New',
      'used': 'Used',
      'publish': 'Publish',
      'save_draft': 'Save Draft',
      'delete_ad': 'Delete Ad',
      'confirm_delete_ad': 'Are you sure you want to delete this ad?',
      
      // Orders
      'order_total': 'Order Total',
      'order_items': 'Order Items',
      'track_order': 'Track Order',
      'cancel_order': 'Cancel Order',
      'confirm_cancel': 'Are you sure you want to cancel this order?',
      'order_cancelled': 'Order cancelled',
      'order_placed_successfully': 'Order placed successfully',
      
      // Success/Error
      'success': 'Success',
      'error_occurred': 'An error occurred',
      'operation_successful': 'Operation successful',
      'operation_failed': 'Operation failed',
      'loading': 'Loading...',
      'saving': 'Saving...',
      'deleting': 'Deleting...',
      
      // Trader specific
      'dashboard': 'Dashboard',
      'our_products': 'Our Products',
      'sales_reports': 'Sales Reports',
      'total_sales': 'Total Sales',
      'total_orders': 'Total Orders',
      'revenue': 'Revenue',
      'new_product': 'New Product',
      'edit_product': 'Edit Product',
      'product_name': 'Product Name',
      'product_description': 'Product Description',
      'stock': 'Stock',
      'in_stock': 'In Stock',
      'out_of_stock': 'Out of Stock',
      'manage_products': 'Manage Products',
      'view_orders': 'View Orders',
      'order_details': 'Order Details',
      'customer_info': 'Customer Information',
      'shipping_status': 'Shipping Status',
      'update_status': 'Update Status',
      
      // OTP/Verification
      'send_verification_code': 'Send Verification Code',
      'enter_verification_code': 'Enter Verification Code',
      'we_sent_code_to': 'We\'ve sent a verification code to',
      'didnt_receive_code': 'Didn\'t receive the code?',
      'resend_code': 'Resend code',
      'use_different_phone': 'Use different phone number',
      'back_to_login_options': 'Back to Login Options',
      'or': 'or',
      'verify_phone': 'Verify Phone Number',
      'i_want_to_sign_up_as': 'I want to sign up as',
      'optional': 'Optional',
      'account_created_successfully': 'Account created successfully!',
      'confirm_password_required': 'Please confirm your password',
      
      // Additional common strings
      'good_game': 'Good Game',
      'about_us_description': 'We Are The GG Website, Which Is Under The Ownership Of A Good Game For Electronic Marketing, '
          'A Saudi Institution With Full Saudi Management. We Specialize In Marketing And Promoting Goods,'
          ' Products And Information About Others, Whether An Individual, An Institution Or A Company,'
          'And The Institution Specializes In Everything Related To Electronic Games, Whether It Was Devices, '
          'Products, Information Or Spare Parts, And That The GG Site Allows The User, Whether An Individual,'
          ' An Institution Or A Company, To Display His Products By Creating An Advertisement On The Site,'
          ' And Also Allows The User, Whether An Individual, An Organization Or A Company, '
          'To Purchase Any Product That Was Advertised Through Users In A Manner That Does Not Contravene'
          ' The Rules And Policies Of Use Of The Site.',
      'message_sent_successfully': 'Message sent successfully!',
      'message_placeholder': 'Love to hear from you, Get in touch 👋',
      'message_required': 'Please enter your message',
      'terms_of_use': 'Terms of use',
      'our_responsibility': 'Our Responsibility',
      'user_registration_conditions': 'User registration conditions',
      'prohibited_goods': 'Prohibited goods',
      'security_policy': 'The security policy of (GG)',
      'terms_content_placeholder': 'This is the content for the selected term. You can add your specific terms and conditions content here.',
      'verification_failed': 'Verification failed',
      'enter_otp_below': 'Enter the OTP authentication code below',
      'continue': 'Continue',
      'resend_code_again': 'Resend the code again',
      'recover_password_description': 'Enter your email address to receive a password reset link',
      'send_reset_link': 'Send Reset Link',
      'reset_code_required': 'Please enter the reset code',
      'new_password_required': 'Please enter a new password',
      'enter_reset_code_and_new_password': 'Enter the reset code sent to your email and create a new password',
      'reset_code': 'Reset Code',
      'reset_password': 'Reset Password',
      'enter_email': 'Enter your email address',
      'order_will_be_delivered_soon': 'Your order will be delivered soon.',
      'see_my_order': 'See my order',
      'go_to_home': 'Go to Home page',
      'error_logging_out': 'Error logging out',

      // Product detail page
      'ad_not_found': 'Ad not found',
      'product_name': 'Product Name',
      'store_name': 'Store Name',
      'purchase_options': 'Purchase Options',
      'buy_now_with_payment': 'Buy Now with Payment',
      'view_cart': 'View Cart',
      'added_to_cart': 'Added to cart!',
      'failed_to_add_to_cart': 'Failed to add to cart',
      'failed_to_load_ad_details': 'Failed to load ad details',
      'failed_to_update_favorite': 'Failed to update favorite',
      'item_added_to_cart_successfully': 'Item added to cart successfully!',
      'error_initiating_payment': 'Error initiating payment',
      'error_adding_to_cart': 'Error adding to cart',
      'product_information': 'Product Information',
      'platform_label': 'Platform',
      'availability': 'Availability',
      'category_label': 'Category',
      'location': 'Location',
      'tap_to_see_reviews': 'Tap to see {count} reviews',
      'published_ago': 'Published {time}',
      'recently_published': 'Recently published',
      'day_ago': 'day ago',
      'days_ago': 'days ago',
      'hour_ago': 'hour ago',
      'hours_ago': 'hours ago',
      'minute_ago': 'minute ago',
      'minutes_ago': 'minutes ago',
      'just_now': 'Just now',
      'buy': 'Buy',
      'ad_details_copied': 'Ad details copied to clipboard!',
      'failed_to_share': 'Failed to share',
      'please_log_in_to_chat': 'Please log in to start a chat',
      'unable_to_find_seller': 'Unable to find seller information',
      'cannot_chat_with_yourself': 'You cannot chat with yourself',
      'failed_to_start_chat': 'Failed to start chat',
      'share': 'Share',
      'favorite': 'Favorite',
      'na': 'N/A',

      // Cart page
      'failed_to_load_cart': 'Failed to load cart',
      'please_log_in_to_view_cart': 'Please log in to view your cart',
      'error_loading_cart': 'Error loading cart',
      'retry': 'Retry',
      'orders_count': '{count} Orders',
      'items_count': '{count} items',
      'add_some_items_to_get_started': 'Add some items to get started',
      'order_id_label': 'Order ID',
      'pickup': 'Pickup',
      'item_removed_from_cart': 'Item removed from cart',
      'failed_to_remove_item': 'Failed to remove item',
      'error_removing_item': 'Error removing item',
      'quantity_updated': 'Quantity updated',
      'failed_to_update_quantity': 'Failed to update quantity',
      'error_updating_quantity': 'Error updating quantity',
      'unknown_store': 'Unknown Store',
      'unknown_item': 'Unknown Item',

      // Checkout page
      'buyer_information': 'Buyer Information',
      'full_name': 'Full Name',
      'email_address': 'Email Address',
      'mobile_number_optional': 'Mobile Number (Optional)',
      'please_enter_name': 'Please enter your name',
      'please_enter_email': 'Please enter your email',
      'please_enter_valid_email': 'Please enter a valid email',
      'please_enter_city': 'Please enter your city',
      'please_enter_address': 'Please enter your address',
      'credit_debit_card_moyasar': 'Credit/Debit Card (Moyasar)',
      'wallet': 'Wallet',
      'card_payment': 'Card Payment',
      'total_amount': 'Total Amount',
      'qty_label': 'Qty',
      'failed_to_complete_checkout': 'Failed to complete checkout',
      'error_processing_checkout': 'Error processing checkout',
      'missing_checkout_session': 'Missing checkout session. Please try again.',
      'payment_successful_order_placed': 'Payment successful! Order placed.',
      'failed_to_finalize_order': 'Failed to finalize order',
      'payment_verification_failed': 'Payment verification failed',
      'payment_failed_try_again': 'Payment failed. Please try again.',
      'checkout_payment': 'Checkout payment',
      'order_placed_success_msg': 'Order placed successfully!',

      // My Orders page
      'in_progress': 'In progress',
      'completed': 'Completed',
      'canceled': 'Canceled',
      'error_loading_orders': 'Error loading orders',
      'no_orders_in_progress': 'No orders in progress',
      'your_active_orders_will_appear_here': 'Your active orders will appear here',
      'no_completed_orders': 'No completed orders',
      'no_canceled_orders': 'No canceled orders',
      'unknown_date': 'Unknown date',
      'invalid_date': 'Invalid date',
      'unknown_product': 'Unknown product',
      'product': 'Product',

      // Order detail page
      'order_id_required': 'Order ID is required',
      'no_auth_token': 'No authentication token found',
      'failed_to_load_order_details': 'Failed to load order details',
      'go_back': 'Go Back',
      'order_not_found': 'Order not found.',
      'print_order': 'Print Order',
      'track_order': 'Track Order',
      'order_items': 'Order Items',
      'no_items_in_order': 'No items found in this order.',
      'seller_label': 'Seller',
      'condition_label': 'Condition',
      'est_delivery': 'Est. Delivery',
      'delivery_confirmed_success': 'Delivery confirmed successfully!',
      'failed_to_confirm_delivery': 'Failed to confirm delivery',
      'already_reviewed': 'You have already reviewed this order',
      'rate_and_review': 'Rate & Review',
      'please_select_rating': 'Please select a rating',
      'review_submitted_success': 'Review submitted successfully!',
      'failed_to_submit_review': 'Failed to submit review',
      'confirm_delivery': 'Confirm Delivery',
      'contact_support': 'Contact Support',
      'cancel_order': 'Cancel Order',
      'rate_the_orders': 'Rate the orders',
      'write_review_optional': 'Write a review (optional)',
      'no_shipping_address': 'No shipping address provided',
      'payment_information': 'Payment Information',
      'order_status_completed': 'Your order has been completed',
      'order_status_shipped': 'Your order has been shipped',
      'order_status_processing': 'Your order is being processed',
      'order_status_pending': 'Your order is pending confirmation',
      'free': 'Free',
      'tax': 'Tax',
      'already_reviewed_rating': 'Already Reviewed',

      // Shipping page
      'receiving_method': 'Receiving method',
      'order_review': 'Order Review',
      'items_in_cart': 'items in cart',
      'discount_codes': 'Discount Codes',
      'billing_summary': 'Billing Summary',
      'please_log_in_to_place_order': 'Please log in to place an order',
      'placing_your_order': 'Placing your order...',
      'failed_to_place_order': 'Failed to place order',
      'error_placing_order': 'Error placing order',
      'name_label': 'Name',
      'phone_number_label': 'Phone Number',
      'region': 'Region',
      'city': 'City',
      'building_number': 'Building Number',
      'street': 'Street',
      'card_number': 'Card number',
      'zip_postal_code': 'Zip/Postal Code',
      'card_security_code': 'Card Security Code',
      'installment_service_from': 'Installment service from',
      'what_is_this': 'What is this?',
      'payment_security_notice': 'We protect your payment information using encryption to provide bank-level security.',
      'enter_coupon_code': 'Enter your coupon code',
      'no_items_in_cart': 'No items in cart',
      'discount': 'Discount',
      'please_acknowledge_privacy_terms': 'Please check to acknowledge our',
      'privacy_terms_policy': 'Privacy & Terms Policy',
      'cart_is_empty': 'Cart is Empty',
      'item_removed_from_cart': 'Item removed from cart',
      'remove_item': 'Remove Item',
      'remove_item_confirm': 'Are you sure you want to remove "{name}" from your cart?',
      'remove': 'Remove',
      'good_game': 'Good Game',
      'security_checkout': 'Security Checkout',
      'address_label': 'Address',

      // Favorites page
      'my_favorites': 'My Favorites',
      'no_items_in_favorites': 'No items in Favorites\nright now!',
      'go_to_home_page': 'Go to Home Page',
      'failed_to_load_favorites': 'Failed to load favorites',
      'location_not_specified': 'Location not specified',
      'favorite_one': '1 Favorite',
      'favorites_many': '{count} Favorites',

      // Messages / Chat list page
      'failed_to_load_chats': 'Failed to load chats',
      'no_conversations_yet': 'No conversations yet',
      'start_chatting_with_sellers': 'Start chatting with sellers about products',
      'unknown_user': 'Unknown User',
      'yesterday': 'Yesterday',

      // Chat detail page
      'chat': 'Chat',
      'chat_not_available': 'Chat not available. Please open this conversation from Messages.',
      'failed_to_load_messages': 'Failed to load messages',
      'failed_to_send_message': 'Failed to send message',
      'ask_about': 'Ask about "{title}"',
      'about_label': 'About',

      // Profile page
      'failed_to_load_profile': 'Failed to load profile',
      'profile_updated_successfully': 'Profile updated successfully',
      'failed_to_update_profile': 'Failed to update profile',
      'failed_to_pick_image_camera': 'Failed to pick image from camera',
      'failed_to_pick_image_gallery': 'Failed to pick image from gallery',
      'select_profile_picture': 'Select Profile Picture',
      'camera': 'Camera',
      'gallery': 'Gallery',
      'shipping_info_updated_successfully': 'Shipping information updated successfully',
      'failed_to_update_shipping_info': 'Failed to update shipping information',
      'banking_info_updated_successfully': 'Banking information updated successfully',
      'failed_to_update_banking_info': 'Failed to update banking information',
      'profile_picture_updated_successfully': 'Profile picture updated successfully',
      'failed_to_update_profile_picture': 'Failed to update profile picture',
      'change_avatar_confirm': 'Change your avatar?',
      'change_avatar_description': 'If you choose yes the profile photo will be changed.',
      'not_set': 'Not set',
      'account_number': 'Account Number',
      'account_holder_name': 'Account Holder Name',
      'iban_number': 'IBAN Number',
      'privacy_setting': 'Privacy setting',
      'avatars': 'Avatars',

      // Wallet page
      'my_wallet': 'My Wallet',
      'failed_to_load_wallet_data': 'Failed to load wallet data',
      'withdrawal_request_submitted': 'Withdrawal request submitted successfully',
      'failed_to_request_withdrawal': 'Failed to request withdrawal',
      'please_enter_valid_amount': 'Please enter a valid amount',
      'wallet_deposit': 'Wallet deposit',
      'failed_to_start_deposit': 'Failed to start deposit',
      'deposit_successful': 'Deposit successful!',
      'deposit_verification_failed': 'Deposit verification failed',
      'deposit_payment_failed': 'Deposit payment failed',
      'loading_wallet_data': 'Loading wallet data...',
      'confirmation': 'Confirmation',
      'submit_profit_request_message': 'Do you want to submit a withdrawal request?',
      'submit_request': 'Submit Request',
      'your_profit': 'Your Profit',
      'number_of_orders': 'Number Of Orders',
      'number_received': 'Number Received',
      'request_withdraw': 'Request Withdraw',
      'request_withdrawal': 'Request Withdrawal',
      'amount_sar': 'Amount (SAR)',
      'account_card_iban': 'Account / Card / IBAN',
      'description_optional': 'Description (optional)',
      'continue_to_payment': 'Continue to payment',
      'submit_request_label': 'Submit request',

      // My Ads page
      'failed_to_load_ads': 'Failed to load ads',
      'ad_deleted_successfully': 'Ad deleted successfully',
      'failed_to_delete_ad': 'Failed to delete ad',
      'no_active_ads': 'No active ads',
      'no_active_ads_message': 'You don\'t have any active ads yet.',
      'no_inactive_ads': 'No inactive ads',
      'no_inactive_ads_message': 'You don\'t have any inactive ads.',
      'active': 'Active',
      'inactive': 'Inactive',
      'sold': 'Sold',
      'delete_ad': 'Delete Ad',
      'delete_ad_confirm': 'Are you sure you want to delete this ad? This action cannot be undone.',
      'post_a_new_ad': 'Post a New ad',
      'just_now': 'Just now',
      'time_days_ago': '{n}d ago',
      'time_hours_ago': '{n}h ago',
      'time_minutes_ago': '{n}m ago',
      'unknown': 'Unknown',
      'shipping_seller': 'Shipping (Seller)',

      // Trader dashboard
      'welcome_back_store': 'Welcome back, Games Store!',
      'store_activity_subtitle': 'Here\'s what\'s happening with your store today.',
      'profit_receive_when_sold': 'Will Receive The Amount When The Order Status Is Sold',
      'recent_activity': 'Recent Activity',
      'no_recent_activity': 'No recent activity found',
      'quick_actions': 'Quick Actions',
      'add_new_product': 'Add New Product',
      'list_new_game': 'List a new game',
      'view_orders': 'View Orders',
      'manage_orders': 'Manage your orders',
      'check_wallet': 'Check Wallet',
      'view_earnings': 'View your earnings',
      'activity': 'Activity',
      'period_week': 'Week',
      'period_month': 'Month',
      'period_quarter': 'Quarter',
      'period_year': 'Year',

      // Trader products
      'delete_product': 'Delete Product',
      'delete_product_confirm': 'Are you sure you want to delete this product?',
      'product_deleted_successfully': 'Product deleted successfully',
      'failed_to_delete_product': 'Failed to delete product',
      'product_status_updated': 'Product status updated',
      'failed_to_update_status': 'Failed to update status',
      'browse_products_subtitle': 'Browse all your ads in different categories',
      'all_items': 'All items',
      'no_products_found': 'No products found',
      'load_more': 'Load More',
      'view_details': 'View Details',
      'deactivate': 'Deactivate',
      'activate': 'Activate',
      'close': 'Close',

      // Trader orders
      'orders_subtitle': 'From here you can follow the progress of orders',
      'no_orders_found': 'No orders found',
      'order_status_updated': 'Order status updated',
      'failed_to_update_order': 'Failed to update order',
      'customer': 'Customer',
      'more': 'More',

      // Trader wallet
      'manage_earnings_withdrawals': 'Manage your earnings and withdrawals',
      'available_balance': 'Available Balance',
      'pending_balance': 'Pending Balance',
      'recent_transactions': 'Recent Transactions',
      'no_transactions_found': 'No transactions found',
      'withdraw_funds': 'Withdraw Funds',

      // Sales reports
      'sales_reports_analytics': 'Sales Reports & Analytics',
      'overview': 'Overview',
      'product_performance': 'Product Performance',
      'trends': 'Trends',
      'total_revenue': 'Total Revenue',
      'total_profit': 'Total Profit',
      'avg_order_value': 'Avg Order Value',
      'daily_sales_breakdown': 'Daily Sales Breakdown',
      'no_data_available': 'No data available',

      // Trader chat
      'no_customer_messages_yet': 'No customer messages yet',
      'no_messages_yet': 'No messages yet',

      // Trader profile
      'manage_trader_profile': 'Manage your trader profile',
      'profile_information': 'Profile Information',
      'store_description': 'Store Description',
      'bank_account_details': 'Bank Account Details',
      'swift_code_label': 'Swift Code',
      'required': 'Required',
      'current_password': 'Current Password',
      'passwords_do_not_match': 'Passwords do not match',
      'password_too_weak': 'Password is too weak',
      'password_changed_successfully': 'Password changed successfully',
      'confirm_new_password': 'Confirm New Password',
      'customer_information': 'Customer Information',
      'order_date': 'Order Date',
      'mark_as_processing': 'Mark as Processing',
      'mark_as_completed': 'Mark as Completed',
      'failed_to_load_categories': 'Failed to load categories',
      'please_select_category': 'Please select a category',
      'please_select_platform': 'Please select a platform',
      'product_created_successfully': 'Product created successfully',
      'product_updated_successfully': 'Product updated successfully',
      'failed_to_create_product': 'Failed to create product',
      'failed_to_update_product': 'Failed to update product',
      'failed_to_pick_images': 'Failed to pick images',
      'item_name': 'Item Name',
      'send_for_admin_review': 'Send for Admin Review',
      'product_images': 'Product Images',
      'tap_to_add_images': 'Tap to add images',
    },
    'ar': {
      // Common
      'app_name': 'تطبيق الألعاب',
      'loading': 'جاري التحميل...',
      'error': 'خطأ',
      'success': 'نجاح',
      'cancel': 'إلغاء',
      'save': 'حفظ',
      'delete': 'حذف',
      'edit': 'تعديل',
      'done': 'تم',
      'next': 'التالي',
      'back': 'رجوع',
      'confirm': 'تأكيد',
      'yes': 'نعم',
      'no': 'لا',
      'ok': 'موافق',
      
      // Auth
      'sign_in': 'تسجيل الدخول',
      'sign_up': 'إنشاء حساب',
      'sign_out': 'تسجيل الخروج',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'confirm_password': 'تأكيد كلمة المرور',
      'forgot_password': 'نسيت كلمة المرور؟',
      'remember_me': 'تذكرني',
      'create_account': 'إنشاء حساب',
      'already_have_account': 'لديك حساب بالفعل؟',
      'dont_have_account': 'ليس لديك حساب؟',
      'trader': 'تاجر',
      'seller': 'بائع',
      'register': 'تسجيل',
      'login': 'دخول',
      'verification': 'التحقق',
      'enter_otp': 'أدخل رمز التحقق',
      'resend_otp': 'إعادة إرسال الرمز',
      'recover_password': 'استعادة كلمة المرور',
      'new_password': 'كلمة مرور جديدة',
      
      // Navigation
      'home': 'الرئيسية',
      'categories': 'الفئات',
      'cart': 'السلة',
      'orders': 'الطلبات',
      'profile': 'الملف الشخصي',
      'notifications': 'الإشعارات',
      'messages': 'الرسائل',
      'favorites': 'المفضلة',
      'wallet': 'المحفظة',
      'settings': 'الإعدادات',
      'about_us': 'من نحن',
      'contact_us': 'اتصل بنا',
      'terms_and_conditions': 'الشروط والأحكام',
      
      // Home
      'featured': 'مميز',
      'popular': 'شائع',
      'recent': 'حديث',
      'see_all': 'عرض الكل',
      'see_less': 'عرض أقل',
      'search': 'بحث',
      'no_results': 'لا توجد نتائج',
      'platforms': 'المنصات',
      'ads': 'الإعلانات',
      'post_new_ad': 'نشر إعلان جديد',
      'no_more_ads_to_load': 'لا مزيد من الإعلانات للتحميل',
      'no_ads_available': 'لا توجد إعلانات متاحة',
      'search_game_placeholder': 'ابحث عن لعبة أو منصة',
      'filter_games': 'تصفية الألعاب',
      'apply_filters': 'تطبيق التصفية',
      
      // Products
      'products': 'المنتجات',
      'product_details': 'تفاصيل المنتج',
      'price': 'السعر',
      'add_to_cart': 'أضف إلى السلة',
      'buy_now': 'اشتري الآن',
      'description': 'الوصف',
      'specifications': 'المواصفات',
      'reviews': 'التقييمات',
      'add_review': 'أضف تقييم',
      'no_reviews': 'لا توجد تقييمات بعد',
      
      // Cart
      'my_cart': 'سلتي',
      'empty_cart': 'سلتك فارغة',
      'total': 'الإجمالي',
      'subtotal': 'المجموع الفرعي',
      'shipping': 'الشحن',
      'checkout': 'الدفع',
      'remove': 'إزالة',
      'quantity': 'الكمية',
      
      // Orders
      'my_orders': 'طلباتي',
      'order_details': 'تفاصيل الطلب',
      'order_id': 'رقم الطلب',
      'order_date': 'تاريخ الطلب',
      'order_status': 'حالة الطلب',
      'pending': 'قيد الانتظار',
      'processing': 'قيد المعالجة',
      'shipped': 'تم الشحن',
      'delivered': 'تم التسليم',
      'cancelled': 'ملغي',
      
      // Profile
      'my_profile': 'ملفي الشخصي',
      'edit_profile': 'تعديل الملف الشخصي',
      'change_password': 'تغيير كلمة المرور',
      'my_ads': 'إعلاناتي',
      'new_ad': 'إعلان جديد',
      'edit_ad': 'تعديل الإعلان',
      
      // Settings
      'language': 'اللغة',
      'theme': 'المظهر',
      'dark_mode': 'الوضع الداكن',
      'light_mode': 'الوضع الفاتح',
      'system_default': 'افتراضي النظام',
      'english': 'الإنجليزية',
      'arabic': 'العربية',
      
      // Actions
      'action': 'إجراء',
      'view_all': 'عرض الكل',
      'add': 'إضافة',
      'update': 'تحديث',
      'view': 'عرض',
      
      // Game Store
      'game_store': 'متجر الألعاب',
      'store_details': 'تفاصيل المتجر',
      'all_products': 'جميع المنتجات',
      'best_selling': 'الأكثر مبيعاً',
      
      // Checkout
      'shipping_information': 'معلومات الشحن',
      'payment_method': 'طريقة الدفع',
      'confirm_order': 'تأكيد الطلب',
      'address': 'العنوان',
      'city': 'المدينة',
      'country': 'الدولة',
      'phone': 'الهاتف',
      'postal_code': 'الرمز البريدي',
      
      // Success
      'order_placed': 'تم تقديم الطلب بنجاح',
      'thank_you': 'شكراً لك على طلبك!',
      
      // Trader
      'dashboard': 'لوحة التحكم',
      'trader_products': 'المنتجات',
      'trader_orders': 'الطلبات',
      'trader_wallet': 'المحفظة',
      'trader_chat': 'الدردشة',
      'trader_profile': 'الملف الشخصي',
      'trader_settings': 'الإعدادات',
      'trader_reports': 'التقارير',
      'new_product': 'منتج جديد',
      'sales_reports': 'تقارير المبيعات',
      'shipping': 'الشحن',
      
      // General
      'welcome': 'مرحباً',
      'goodbye': 'وداعاً',
      'please_wait': 'يرجى الانتظار...',
      'something_went_wrong': 'حدث خطأ ما',
      'try_again': 'حاول مرة أخرى',
      'no_data': 'لا توجد بيانات متاحة',
      'language_theme': 'اللغة والمظهر',
      'manage_account_settings': 'إدارة إعدادات حسابك',
      'logout_confirmation': 'هل أنت متأكد أنك تريد تسجيل الخروج؟',
      
      // Auth messages
      'email_or_phone_required': 'البريد الإلكتروني أو رقم الهاتف مطلوب',
      'password_required': 'كلمة المرور مطلوبة',
      'invalid_verification_code': 'رمز التحقق غير صحيح. يرجى المحاولة مرة أخرى.',
      'enter_complete_code': 'يرجى إدخال الرمز المكون من 6 أرقام',
      'no_account_found': 'لم يتم العثور على حساب بهذا الرقم. يرجى التسجيل أولاً.',
      'failed_send_code': 'فشل إرسال رمز التحقق',
      'failed_resend_code': 'فشل إعادة إرسال الرمز',
      'valid_phone_required': 'أدخل رقم هاتف دولي صحيح',
      'passwords_not_match': 'كلمات المرور غير متطابقة',
      'password_min_length': 'يجب أن تكون كلمة المرور 6 أحرف على الأقل',
      'agree_terms': 'يرجى الموافقة على الشروط والأحكام',
      'name': 'الاسم',
      'phone': 'الهاتف',
      'phone_number': 'رقم الهاتف',
      'email_or_phone': 'البريد الإلكتروني أو رقم الهاتف',
      'enter_email_or_phone': 'أدخل بريدك الإلكتروني أو رقم هاتفك',
      'enter_password': 'أدخل كلمة المرور',
      'enter_phone': 'أدخل رقم هاتفك',
      'switch_to_otp': 'تسجيل الدخول برمز التحقق',
      'switch_to_email': 'تسجيل الدخول بالبريد/كلمة المرور',
      'verify_phone': 'التحقق من رقم الهاتف',
      'otp_sent': 'تم إرسال رمز التحقق',
      'resend_in': 'إعادة الإرسال خلال',
      'seconds': 'ثانية',
      
      // Additional common
      'name_required': 'الاسم مطلوب',
      'email_required': 'البريد الإلكتروني مطلوب',
      'phone_required': 'رقم الهاتف مطلوب',
      'city_required': 'المدينة مطلوبة',
      'invalid_email': 'عنوان بريد إلكتروني غير صحيح',
      'password_too_short': 'يجب أن تكون كلمة المرور 6 أحرف على الأقل',
      'agree_terms_conditions': 'أوافق على الشروط والأحكام',
      'select_role': 'اختر الدور',
      'user': 'مستخدم',
      'join_as_trader': 'انضم كتاجر',
      'switch_to_user': 'التبديل إلى لوحة المستخدم',
      'join_as_user': 'انضم كمستخدم',
      'help': 'مساعدة',
      
      // Store/Product
      'store': 'المتجر',
      'seller_name': 'اسم البائع',
      'seller_info': 'معلومات البائع',
      'all_products': 'جميع المنتجات',
      'featured_products': 'المنتجات المميزة',
      'popular_products': 'المنتجات الشائعة',
      'recent_products': 'المنتجات الحديثة',
      'best_selling_products': 'الأكثر مبيعاً',
      
      // Cart & Checkout
      'items': 'عناصر',
      'item': 'عنصر',
      'proceed_to_checkout': 'المتابعة إلى الدفع',
      'continue_shopping': 'متابعة التسوق',
      'shipping_address': 'عنوان الشحن',
      'billing_address': 'عنوان الفواتير',
      'select_address': 'اختر العنوان',
      'add_new_address': 'إضافة عنوان جديد',
      'payment_details': 'تفاصيل الدفع',
      'order_summary': 'ملخص الطلب',
      'place_order': 'تقديم الطلب',
      
      // Wallet
      'balance': 'الرصيد',
      'transactions': 'المعاملات',
      'add_funds': 'إضافة أموال',
      'withdraw': 'سحب',
      'transaction_history': 'سجل المعاملات',
      'amount': 'المبلغ',
      'date': 'التاريخ',
      'type': 'النوع',
      'status': 'الحالة',
      'credit': 'ائتمان',
      'debit': 'خصم',
      
      // Chat/Messages
      'no_messages': 'لا توجد رسائل بعد',
      'type_message': 'اكتب رسالة...',
      'send': 'إرسال',
      'online': 'متصل',
      'offline': 'غير متصل',
      'typing': 'يكتب...',
      'no_chats': 'لا توجد محادثات متاحة',
      'start_conversation': 'بدء محادثة',
      
      // Notifications
      'no_notifications': 'لا توجد إشعارات',
      'mark_all_read': 'وضع علامة مقروءة على الكل',
      'clear_all': 'مسح الكل',
      'notification': 'إشعار',
      'notifications': 'الإشعارات',
      
      // Profile
      'personal_info': 'المعلومات الشخصية',
      'shipping_info': 'معلومات الشحن',
      'banking_info': 'المعلومات المصرفية',
      'region': 'المنطقة',
      'district': 'الحي',
      'street': 'الشارع',
      'building_number': 'رقم المبنى',
      'postal_code': 'الرمز البريدي',
      'bank_name': 'اسم البنك',
      'account_holder': 'صاحب الحساب',
      'account_number': 'رقم الحساب',
      'iban': 'رقم الآيبان',
      'update_profile': 'تحديث الملف الشخصي',
      'change_photo': 'تغيير الصورة',
      
      // Ads
      'create_ad': 'إنشاء إعلان',
      'edit_ad': 'تعديل الإعلان',
      'ad_title': 'عنوان الإعلان',
      'ad_description': 'الوصف',
      'ad_price': 'السعر',
      'ad_category': 'الفئة',
      'ad_images': 'الصور',
      'add_images': 'إضافة صور',
      'select_category': 'اختر الفئة',
      'select_platform': 'اختر المنصة',
      'condition': 'الحالة',
      'new': 'جديد',
      'used': 'مستعمل',
      'publish': 'نشر',
      'save_draft': 'حفظ كمسودة',
      'delete_ad': 'حذف الإعلان',
      'confirm_delete_ad': 'هل أنت متأكد أنك تريد حذف هذا الإعلان؟',
      
      // Orders
      'order_total': 'إجمالي الطلب',
      'order_items': 'عناصر الطلب',
      'track_order': 'تتبع الطلب',
      'cancel_order': 'إلغاء الطلب',
      'confirm_cancel': 'هل أنت متأكد أنك تريد إلغاء هذا الطلب؟',
      'order_cancelled': 'تم إلغاء الطلب',
      'order_placed_successfully': 'تم تقديم الطلب بنجاح',
      
      // Success/Error
      'success': 'نجاح',
      'error_occurred': 'حدث خطأ',
      'operation_successful': 'تمت العملية بنجاح',
      'operation_failed': 'فشلت العملية',
      'loading': 'جاري التحميل...',
      'saving': 'جاري الحفظ...',
      'deleting': 'جاري الحذف...',
      
      // Trader specific
      'dashboard': 'لوحة التحكم',
      'our_products': 'منتجاتنا',
      'sales_reports': 'تقارير المبيعات',
      'total_sales': 'إجمالي المبيعات',
      'total_orders': 'إجمالي الطلبات',
      'revenue': 'الإيرادات',
      'new_product': 'منتج جديد',
      'edit_product': 'تعديل المنتج',
      'product_name': 'اسم المنتج',
      'product_description': 'وصف المنتج',
      'stock': 'المخزون',
      'in_stock': 'متوفر',
      'out_of_stock': 'غير متوفر',
      'manage_products': 'إدارة المنتجات',
      'view_orders': 'عرض الطلبات',
      'order_details': 'تفاصيل الطلب',
      'customer_info': 'معلومات العميل',
      'shipping_status': 'حالة الشحن',
      'update_status': 'تحديث الحالة',
      
      // OTP/Verification
      'send_verification_code': 'إرسال رمز التحقق',
      'enter_verification_code': 'أدخل رمز التحقق',
      'we_sent_code_to': 'لقد أرسلنا رمز التحقق إلى',
      'didnt_receive_code': 'لم تستلم الرمز؟',
      'resend_code': 'إعادة إرسال الرمز',
      'use_different_phone': 'استخدام رقم هاتف مختلف',
      'back_to_login_options': '← العودة إلى خيارات تسجيل الدخول',
      'or': 'أو',
      'verify_phone': 'التحقق من رقم الهاتف',
      'i_want_to_sign_up_as': 'أريد التسجيل كـ',
      'optional': 'اختياري',
      'account_created_successfully': 'تم إنشاء الحساب بنجاح!',
      'confirm_password_required': 'يرجى تأكيد كلمة المرور',
      
      // Additional common strings
      'good_game': 'جود جيم',
      'about_us_description': 'نحن موقع GG، الذي يتبع ملكية جود جيم للتسويق الإلكتروني، '
          'مؤسسة سعودية بإدارة سعودية كاملة. نتخصص في تسويق وترويج البضائع،'
          ' المنتجات والمعلومات عن الآخرين، سواء كان فرداً أو مؤسسة أو شركة،'
          'وتتخصص المؤسسة في كل ما يتعلق بالألعاب الإلكترونية، سواء كانت أجهزة، '
          'منتجات، معلومات أو قطع غيار، وأن موقع GG يسمح للمستخدم، سواء كان فرداً،'
          ' مؤسسة أو شركة، بعرض منتجاته من خلال إنشاء إعلان على الموقع،'
          ' وأيضاً يسمح للمستخدم، سواء كان فرداً أو منظمة أو شركة، '
          'بشراء أي منتج تم الإعلان عنه من خلال المستخدمين بطريقة لا تخالف'
          ' القواعد وسياسات استخدام الموقع.',
      'message_sent_successfully': 'تم إرسال الرسالة بنجاح!',
      'message_placeholder': 'نحب أن نسمع منك، تواصل معنا 👋',
      'message_required': 'يرجى إدخال رسالتك',
      'terms_of_use': 'شروط الاستخدام',
      'our_responsibility': 'مسؤوليتنا',
      'user_registration_conditions': 'شروط تسجيل المستخدم',
      'prohibited_goods': 'البضائع المحظورة',
      'security_policy': 'سياسة الأمان لـ (GG)',
      'terms_content_placeholder': 'هذا هو المحتوى للبند المحدد. يمكنك إضافة محتوى الشروط والأحكام المحدد هنا.',
      'verification_failed': 'فشل التحقق',
      'enter_otp_below': 'أدخل رمز التحقق أدناه',
      'continue': 'متابعة',
      'resend_code_again': 'إعادة إرسال الرمز مرة أخرى',
      'recover_password_description': 'أدخل عنوان بريدك الإلكتروني لتلقي رابط إعادة تعيين كلمة المرور',
      'send_reset_link': 'إرسال رابط إعادة التعيين',
      'reset_code_required': 'يرجى إدخال رمز إعادة التعيين',
      'new_password_required': 'يرجى إدخال كلمة مرور جديدة',
      'enter_reset_code_and_new_password': 'أدخل رمز إعادة التعيين المرسل إلى بريدك الإلكتروني وأنشئ كلمة مرور جديدة',
      'reset_code': 'رمز إعادة التعيين',
      'reset_password': 'إعادة تعيين كلمة المرور',
      'enter_email': 'أدخل عنوان بريدك الإلكتروني',
      'order_will_be_delivered_soon': 'سيتم تسليم طلبك قريباً.',
      'see_my_order': 'عرض طلبي',
      'go_to_home': 'الذهاب إلى الصفحة الرئيسية',
      'error_logging_out': 'خطأ في تسجيل الخروج',

      // Product detail page
      'ad_not_found': 'الإعلان غير موجود',
      'product_name': 'اسم المنتج',
      'store_name': 'اسم المتجر',
      'purchase_options': 'خيارات الشراء',
      'buy_now_with_payment': 'اشتري الآن بالدفع',
      'view_cart': 'عرض السلة',
      'added_to_cart': 'تمت الإضافة إلى السلة!',
      'failed_to_add_to_cart': 'فشل الإضافة إلى السلة',
      'failed_to_load_ad_details': 'فشل تحميل تفاصيل الإعلان',
      'failed_to_update_favorite': 'فشل تحديث المفضلة',
      'item_added_to_cart_successfully': 'تمت إضافة المنتج إلى السلة بنجاح!',
      'error_initiating_payment': 'خطأ في بدء الدفع',
      'error_adding_to_cart': 'خطأ في الإضافة إلى السلة',
      'product_information': 'معلومات المنتج',
      'platform_label': 'المنصة',
      'availability': 'التوفر',
      'category_label': 'الفئة',
      'location': 'الموقع',
      'tap_to_see_reviews': '(اضغط لعرض {count} تقييمات)',
      'published_ago': 'نُشر {time}',
      'recently_published': 'نُشر مؤخراً',
      'day_ago': 'يوم',
      'days_ago': 'أيام',
      'hour_ago': 'ساعة',
      'hours_ago': 'ساعات',
      'minute_ago': 'دقيقة',
      'minutes_ago': 'دقائق',
      'just_now': 'الآن',
      'buy': 'شراء',
      'ad_details_copied': 'تم نسخ تفاصيل الإعلان!',
      'failed_to_share': 'فشل المشاركة',
      'please_log_in_to_chat': 'يرجى تسجيل الدخول لبدء المحادثة',
      'unable_to_find_seller': 'تعذر العثور على معلومات البائع',
      'cannot_chat_with_yourself': 'لا يمكنك المحادثة مع نفسك',
      'failed_to_start_chat': 'فشل بدء المحادثة',
      'share': 'مشاركة',
      'favorite': 'المفضلة',
      'na': 'غير متوفر',

      // Cart page
      'failed_to_load_cart': 'فشل تحميل السلة',
      'please_log_in_to_view_cart': 'يرجى تسجيل الدخول لعرض سلتك',
      'error_loading_cart': 'خطأ في تحميل السلة',
      'retry': 'إعادة المحاولة',
      'orders_count': '{count} طلبات',
      'items_count': '{count} عناصر',
      'add_some_items_to_get_started': 'أضف بعض المنتجات للبدء',
      'order_id_label': 'رقم الطلب',
      'pickup': 'استلام',
      'item_removed_from_cart': 'تمت إزالة المنتج من السلة',
      'failed_to_remove_item': 'فشل إزالة المنتج',
      'error_removing_item': 'خطأ في إزالة المنتج',
      'quantity_updated': 'تم تحديث الكمية',
      'failed_to_update_quantity': 'فشل تحديث الكمية',
      'error_updating_quantity': 'خطأ في تحديث الكمية',
      'unknown_store': 'متجر غير معروف',
      'unknown_item': 'منتج غير معروف',

      // Checkout page
      'buyer_information': 'معلومات المشتري',
      'full_name': 'الاسم الكامل',
      'email_address': 'البريد الإلكتروني',
      'mobile_number_optional': 'رقم الجوال (اختياري)',
      'please_enter_name': 'يرجى إدخال اسمك',
      'please_enter_email': 'يرجى إدخال بريدك الإلكتروني',
      'please_enter_valid_email': 'يرجى إدخال بريد إلكتروني صحيح',
      'please_enter_city': 'يرجى إدخال مدينتك',
      'please_enter_address': 'يرجى إدخال عنوانك',
      'credit_debit_card_moyasar': 'بطاقة ائتمان/خصم (موياسر)',
      'wallet': 'المحفظة',
      'card_payment': 'الدفع بالبطاقة',
      'total_amount': 'المبلغ الإجمالي',
      'qty_label': 'الكمية',
      'order_placed_success_msg': 'تم تقديم الطلب بنجاح!',
      'failed_to_complete_checkout': 'فشل إتمام الدفع',
      'error_processing_checkout': 'خطأ في معالجة الدفع',
      'missing_checkout_session': 'جلسة الدفع مفقودة. يرجى المحاولة مرة أخرى.',
      'payment_successful_order_placed': 'تم الدفع بنجاح! تم تقديم الطلب.',
      'failed_to_finalize_order': 'فشل إتمام الطلب',
      'payment_verification_failed': 'فشل التحقق من الدفع',
      'payment_failed_try_again': 'فشل الدفع. يرجى المحاولة مرة أخرى.',
      'checkout_payment': 'دفع الطلب',

      // My Orders page
      'in_progress': 'قيد التنفيذ',
      'completed': 'مكتمل',
      'canceled': 'ملغي',
      'error_loading_orders': 'خطأ في تحميل الطلبات',
      'no_orders_in_progress': 'لا توجد طلبات قيد التنفيذ',
      'your_active_orders_will_appear_here': 'ستظهر طلباتك النشطة هنا',
      'no_completed_orders': 'لا توجد طلبات مكتملة',
      'no_canceled_orders': 'لا توجد طلبات ملغاة',
      'unknown_date': 'تاريخ غير معروف',
      'invalid_date': 'تاريخ غير صالح',
      'unknown_product': 'منتج غير معروف',
      'product': 'منتج',

      // Order detail page
      'order_id_required': 'معرف الطلب مطلوب',
      'no_auth_token': 'لم يتم العثور على رمز المصادقة',
      'failed_to_load_order_details': 'فشل تحميل تفاصيل الطلب',
      'go_back': 'رجوع',
      'order_not_found': 'الطلب غير موجود.',
      'print_order': 'طباعة الطلب',
      'track_order': 'تتبع الطلب',
      'order_items': 'عناصر الطلب',
      'no_items_in_order': 'لا توجد عناصر في هذا الطلب.',
      'seller_label': 'البائع',
      'condition_label': 'الحالة',
      'est_delivery': 'التسليم المتوقع',
      'delivery_confirmed_success': 'تم تأكيد الاستلام بنجاح!',
      'failed_to_confirm_delivery': 'فشل تأكيد الاستلام',
      'already_reviewed': 'لقد قمت بتقييم هذا الطلب مسبقاً',
      'rate_and_review': 'تقييم ومراجعة',
      'please_select_rating': 'يرجى اختيار التقييم',
      'review_submitted_success': 'تم إرسال التقييم بنجاح!',
      'failed_to_submit_review': 'فشل إرسال التقييم',
      'confirm_delivery': 'تأكيد الاستلام',
      'contact_support': 'الاتصال بالدعم',
      'cancel_order': 'إلغاء الطلب',
      'rate_the_orders': 'قيّم الطلبات',
      'write_review_optional': 'اكتب مراجعة (اختياري)',
      'no_shipping_address': 'لم يتم تقديم عنوان الشحن',
      'payment_information': 'معلومات الدفع',
      'order_status_completed': 'تم إكمال طلبك',
      'order_status_shipped': 'تم شحن طلبك',
      'order_status_processing': 'جاري معالجة طلبك',
      'order_status_pending': 'طلبك في انتظار التأكيد',
      'free': 'مجاني',
      'tax': 'الضريبة',
      'already_reviewed_rating': 'تم التقييم مسبقاً',

      // Shipping page
      'receiving_method': 'طريقة الاستلام',
      'order_review': 'مراجعة الطلب',
      'items_in_cart': 'عناصر في السلة',
      'discount_codes': 'أكواد الخصم',
      'billing_summary': 'ملخص الفاتورة',
      'please_log_in_to_place_order': 'يرجى تسجيل الدخول لتقديم الطلب',
      'placing_your_order': 'جاري تقديم طلبك...',
      'failed_to_place_order': 'فشل تقديم الطلب',
      'error_placing_order': 'خطأ في تقديم الطلب',
      'name_label': 'الاسم',
      'phone_number_label': 'رقم الهاتف',
      'region': 'المنطقة',
      'building_number': 'رقم المبنى',
      'street': 'الشارع',
      'card_number': 'رقم البطاقة',
      'zip_postal_code': 'الرمز البريدي',
      'card_security_code': 'رمز أمان البطاقة',
      'installment_service_from': 'خدمة التقسيط من',
      'what_is_this': 'ما هذا؟',
      'payment_security_notice': 'نحن نحمي معلومات الدفع الخاصة بك باستخدام التشفير لتوفير أمان بمستوى البنك.',
      'enter_coupon_code': 'أدخل رمز القسيمة',
      'no_items_in_cart': 'لا توجد عناصر في السلة',
      'discount': 'الخصم',
      'please_acknowledge_privacy_terms': 'يرجى الموافقة على',
      'privacy_terms_policy': 'سياسة الخصوصية والشروط',
      'cart_is_empty': 'السلة فارغة',
      'item_removed_from_cart': 'تم إزالة المنتج من السلة',
      'remove_item': 'إزالة المنتج',
      'remove_item_confirm': 'هل أنت متأكد أنك تريد إزالة "{name}" من السلة؟',
      'remove': 'إزالة',
      'good_game': 'Good Game',
      'security_checkout': 'الدفع الآمن',
      'address_label': 'العنوان',

      // Favorites page
      'my_favorites': 'المفضلة',
      'no_items_in_favorites': 'لا توجد عناصر في المفضلة\nحالياً!',
      'go_to_home_page': 'الذهاب للصفحة الرئيسية',
      'failed_to_load_favorites': 'فشل تحميل المفضلة',
      'location_not_specified': 'الموقع غير محدد',
      'favorite_one': 'عنصر واحد في المفضلة',
      'favorites_many': '{count} عناصر في المفضلة',

      // Messages / Chat list page
      'failed_to_load_chats': 'فشل تحميل المحادثات',
      'no_conversations_yet': 'لا توجد محادثات بعد',
      'start_chatting_with_sellers': 'ابدأ المحادثة مع البائعين حول المنتجات',
      'unknown_user': 'مستخدم غير معروف',
      'yesterday': 'أمس',

      // Chat detail page
      'chat': 'دردشة',
      'chat_not_available': 'الدردشة غير متاحة. يرجى فتح المحادثة من الرسائل.',
      'failed_to_load_messages': 'فشل تحميل الرسائل',
      'failed_to_send_message': 'فشل إرسال الرسالة',
      'ask_about': 'اسأل عن "{title}"',
      'about_label': 'حول',

      // Profile page
      'failed_to_load_profile': 'فشل تحميل الملف الشخصي',
      'profile_updated_successfully': 'تم تحديث الملف الشخصي بنجاح',
      'failed_to_update_profile': 'فشل تحديث الملف الشخصي',
      'failed_to_pick_image_camera': 'فشل التقاط صورة من الكاميرا',
      'failed_to_pick_image_gallery': 'فشل اختيار صورة من المعرض',
      'select_profile_picture': 'اختر صورة الملف الشخصي',
      'camera': 'الكاميرا',
      'gallery': 'المعرض',
      'shipping_info_updated_successfully': 'تم تحديث معلومات الشحن بنجاح',
      'failed_to_update_shipping_info': 'فشل تحديث معلومات الشحن',
      'banking_info_updated_successfully': 'تم تحديث المعلومات المصرفية بنجاح',
      'failed_to_update_banking_info': 'فشل تحديث المعلومات المصرفية',
      'profile_picture_updated_successfully': 'تم تحديث صورة الملف الشخصي بنجاح',
      'failed_to_update_profile_picture': 'فشل تحديث صورة الملف الشخصي',
      'change_avatar_confirm': 'تغيير الصورة الرمزية؟',
      'change_avatar_description': 'إذا اخترت نعم سيتم تغيير صورة الملف الشخصي.',
      'not_set': 'غير محدد',
      'account_number': 'رقم الحساب',
      'account_holder_name': 'اسم صاحب الحساب',
      'iban_number': 'رقم الآيبان',
      'privacy_setting': 'إعدادات الخصوصية',
      'avatars': 'الصور الرمزية',

      // Wallet page
      'my_wallet': 'محفظتي',
      'failed_to_load_wallet_data': 'فشل تحميل بيانات المحفظة',
      'withdrawal_request_submitted': 'تم إرسال طلب السحب بنجاح',
      'failed_to_request_withdrawal': 'فشل طلب السحب',
      'please_enter_valid_amount': 'يرجى إدخال مبلغ صحيح',
      'wallet_deposit': 'إيداع المحفظة',
      'failed_to_start_deposit': 'فشل بدء الإيداع',
      'deposit_successful': 'تم الإيداع بنجاح!',
      'deposit_verification_failed': 'فشل التحقق من الإيداع',
      'deposit_payment_failed': 'فشل دفع الإيداع',
      'loading_wallet_data': 'جاري تحميل بيانات المحفظة...',
      'confirmation': 'تأكيد',
      'submit_profit_request_message': 'هل تريد إرسال طلب سحب؟',
      'submit_request': 'إرسال الطلب',
      'your_profit': 'أرباحك',
      'number_of_orders': 'عدد الطلبات',
      'number_received': 'عدد المستلم',
      'request_withdraw': 'طلب سحب',
      'request_withdrawal': 'طلب السحب',
      'amount_sar': 'المبلغ (ر.س)',
      'account_card_iban': 'الحساب / البطاقة / الآيبان',
      'description_optional': 'الوصف (اختياري)',
      'continue_to_payment': 'متابعة للدفع',
      'submit_request_label': 'إرسال الطلب',

      // My Ads page
      'failed_to_load_ads': 'فشل تحميل الإعلانات',
      'ad_deleted_successfully': 'تم حذف الإعلان بنجاح',
      'failed_to_delete_ad': 'فشل حذف الإعلان',
      'no_active_ads': 'لا توجد إعلانات نشطة',
      'no_active_ads_message': 'ليس لديك أي إعلانات نشطة بعد.',
      'no_inactive_ads': 'لا توجد إعلانات غير نشطة',
      'no_inactive_ads_message': 'ليس لديك أي إعلانات غير نشطة.',
      'active': 'نشط',
      'inactive': 'غير نشط',
      'sold': 'مباع',
      'delete_ad': 'حذف الإعلان',
      'delete_ad_confirm': 'هل أنت متأكد أنك تريد حذف هذا الإعلان؟ لا يمكن التراجع عن هذا الإجراء.',
      'post_a_new_ad': 'نشر إعلان جديد',
      'just_now': 'الآن',
      'time_days_ago': 'منذ {n} يوم',
      'time_hours_ago': 'منذ {n} ساعة',
      'time_minutes_ago': 'منذ {n} دقيقة',
      'unknown': 'غير معروف',
      'shipping_seller': 'الشحن (البائع)',

      // Trader dashboard
      'welcome_back_store': 'مرحباً بعودتك، متجر الألعاب!',
      'store_activity_subtitle': 'إليك ما يحدث في متجرك اليوم.',
      'profit_receive_when_sold': 'ستستلم المبلغ عندما تكون حالة الطلب مباع',
      'recent_activity': 'النشاط الأخير',
      'no_recent_activity': 'لا يوجد نشاط حديث',
      'quick_actions': 'إجراءات سريعة',
      'add_new_product': 'إضافة منتج جديد',
      'list_new_game': 'إدراج لعبة جديدة',
      'view_orders': 'عرض الطلبات',
      'manage_orders': 'إدارة طلباتك',
      'check_wallet': 'التحقق من المحفظة',
      'view_earnings': 'عرض أرباحك',
      'activity': 'نشاط',
      'period_week': 'أسبوع',
      'period_month': 'شهر',
      'period_quarter': 'ربع سنة',
      'period_year': 'سنة',

      // Trader products
      'delete_product': 'حذف المنتج',
      'delete_product_confirm': 'هل أنت متأكد من حذف هذا المنتج؟',
      'product_deleted_successfully': 'تم حذف المنتج بنجاح',
      'failed_to_delete_product': 'فشل في حذف المنتج',
      'product_status_updated': 'تم تحديث حالة المنتج',
      'failed_to_update_status': 'فشل في تحديث الحالة',
      'browse_products_subtitle': 'تصفح جميع إعلاناتك في فئات مختلفة',
      'all_items': 'جميع العناصر',
      'no_products_found': 'لم يتم العثور على منتجات',
      'load_more': 'تحميل المزيد',
      'view_details': 'عرض التفاصيل',
      'deactivate': 'إلغاء التفعيل',
      'activate': 'تفعيل',
      'close': 'إغلاق',

      // Trader orders
      'orders_subtitle': 'من هنا يمكنك متابعة تقدم الطلبات',
      'no_orders_found': 'لم يتم العثور على طلبات',
      'order_status_updated': 'تم تحديث حالة الطلب',
      'failed_to_update_order': 'فشل في تحديث الطلب',
      'customer': 'العميل',
      'more': 'المزيد',

      // Trader wallet
      'manage_earnings_withdrawals': 'إدارة أرباحك وسحوباتك',
      'available_balance': 'الرصيد المتاح',
      'pending_balance': 'الرصيد المعلق',
      'recent_transactions': 'المعاملات الأخيرة',
      'no_transactions_found': 'لم يتم العثور على معاملات',
      'withdraw_funds': 'سحب الأموال',

      // Sales reports
      'sales_reports_analytics': 'تقارير المبيعات والتحليلات',
      'overview': 'نظرة عامة',
      'product_performance': 'أداء المنتجات',
      'trends': 'الاتجاهات',
      'total_revenue': 'إجمالي الإيرادات',
      'total_profit': 'إجمالي الأرباح',
      'avg_order_value': 'متوسط قيمة الطلب',
      'daily_sales_breakdown': 'تفصيل المبيعات اليومية',
      'no_data_available': 'لا توجد بيانات متاحة',

      // Trader chat
      'no_customer_messages_yet': 'لا توجد رسائل من العملاء بعد',
      'no_messages_yet': 'لا توجد رسائل بعد',

      // Trader profile
      'manage_trader_profile': 'إدارة ملف التاجر الشخصي',
      'profile_information': 'معلومات الملف الشخصي',
      'store_description': 'وصف المتجر',
      'bank_account_details': 'تفاصيل الحساب البنكي',
      'swift_code_label': 'رمز سويفت',
      'required': 'مطلوب',
      'current_password': 'كلمة المرور الحالية',
      'passwords_do_not_match': 'كلمات المرور غير متطابقة',
      'password_too_weak': 'كلمة المرور ضعيفة جداً',
      'password_changed_successfully': 'تم تغيير كلمة المرور بنجاح',
      'confirm_new_password': 'تأكيد كلمة المرور الجديدة',
      'customer_information': 'معلومات العميل',
      'order_date': 'تاريخ الطلب',
      'mark_as_processing': 'تعليم كمعالج',
      'mark_as_completed': 'تعليم كمكتمل',
      'failed_to_load_categories': 'فشل تحميل الفئات',
      'please_select_category': 'يرجى اختيار فئة',
      'please_select_platform': 'يرجى اختيار المنصة',
      'product_created_successfully': 'تم إنشاء المنتج بنجاح',
      'product_updated_successfully': 'تم تحديث المنتج بنجاح',
      'failed_to_create_product': 'فشل في إنشاء المنتج',
      'failed_to_update_product': 'فشل في تحديث المنتج',
      'failed_to_pick_images': 'فشل في اختيار الصور',
      'item_name': 'اسم المنتج',
      'send_for_admin_review': 'إرسال للمراجعة من الإدارة',
      'product_images': 'صور المنتج',
      'tap_to_add_images': 'اضغط لإضافة صور',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  // Helper methods for common translations
  String get appName => translate('app_name');
  String get loading => translate('loading');
  String get error => translate('error');
  String get success => translate('success');
  String get cancel => translate('cancel');
  String get save => translate('save');
  String get delete => translate('delete');
  String get edit => translate('edit');
  String get done => translate('done');
  String get next => translate('next');
  String get back => translate('back');
  String get confirm => translate('confirm');
  String get yes => translate('yes');
  String get no => translate('no');
  String get ok => translate('ok');
  
  // Auth
  String get signIn => translate('sign_in');
  String get signUp => translate('sign_up');
  String get signOut => translate('sign_out');
  String get email => translate('email');
  String get password => translate('password');
  String get confirmPassword => translate('confirm_password');
  String get forgotPassword => translate('forgot_password');
  String get rememberMe => translate('remember_me');
  String get createAccount => translate('create_account');
  String get alreadyHaveAccount => translate('already_have_account');
  String get dontHaveAccount => translate('dont_have_account');
  String get trader => translate('trader');
  String get seller => translate('seller');
  String get register => translate('register');
  String get login => translate('login');
  String get verification => translate('verification');
  String get enterOtp => translate('enter_otp');
  String get resendOtp => translate('resend_otp');
  String get recoverPassword => translate('recover_password');
  String get newPassword => translate('new_password');
  
  // Navigation
  String get home => translate('home');
  String get categories => translate('categories');
  String get cart => translate('cart');
  String get orders => translate('orders');
  String get profile => translate('profile');
  String get notifications => translate('notifications');
  String get messages => translate('messages');
  String get favorites => translate('favorites');
  String get wallet => translate('wallet');
  String get settings => translate('settings');
  String get aboutUs => translate('about_us');
  String get contactUs => translate('contact_us');
  String get termsAndConditions => translate('terms_and_conditions');
  String get switchToUser => translate('switch_to_user');
  String get joinAsUser => translate('join_as_user');
  String get help => translate('help');

  // Home
  String get featured => translate('featured');
  String get popular => translate('popular');
  String get recent => translate('recent');
  String get seeAll => translate('see_all');
  String get seeLess => translate('see_less');
  String get search => translate('search');
  String get noResults => translate('no_results');
  String get platforms => translate('platforms');
  String get ads => translate('ads');
  String get postNewAd => translate('post_new_ad');
  String get noMoreAdsToLoad => translate('no_more_ads_to_load');
  String get noAdsAvailable => translate('no_ads_available');
  String get searchGamePlaceholder => translate('search_game_placeholder');
  String get filterGames => translate('filter_games');
  String get applyFilters => translate('apply_filters');

  // Product detail
  String get adNotFound => translate('ad_not_found');
  String get productName => translate('product_name');
  String get storeName => translate('store_name');
  String get purchaseOptions => translate('purchase_options');
  String get buyNowWithPayment => translate('buy_now_with_payment');
  String get viewCart => translate('view_cart');
  String get addedToCart => translate('added_to_cart');
  String get failedToAddToCart => translate('failed_to_add_to_cart');
  String get failedToLoadAdDetails => translate('failed_to_load_ad_details');
  String get failedToUpdateFavorite => translate('failed_to_update_favorite');
  String get itemAddedToCartSuccessfully => translate('item_added_to_cart_successfully');
  String get errorInitiatingPayment => translate('error_initiating_payment');
  String get errorAddingToCart => translate('error_adding_to_cart');
  String get productInformation => translate('product_information');
  String get platformLabel => translate('platform_label');
  String get availability => translate('availability');
  String get categoryLabel => translate('category_label');
  String get statusLabel => translate('status');
  String get date => translate('date');
  String get type => translate('type');
  String get location => translate('location');
  String get tapToSeeReviews => translate('tap_to_see_reviews');
  String get publishedAgo => translate('published_ago');
  String get recentlyPublished => translate('recently_published');
  String get dayAgo => translate('day_ago');
  String get daysAgo => translate('days_ago');
  String get hourAgo => translate('hour_ago');
  String get hoursAgo => translate('hours_ago');
  String get minuteAgo => translate('minute_ago');
  String get minutesAgo => translate('minutes_ago');
  String get justNow => translate('just_now');
  String get buy => translate('buy');
  String get adDetailsCopied => translate('ad_details_copied');
  String get failedToShare => translate('failed_to_share');
  String get pleaseLogInToChat => translate('please_log_in_to_chat');
  String get unableToFindSeller => translate('unable_to_find_seller');
  String get cannotChatWithYourself => translate('cannot_chat_with_yourself');
  String get failedToStartChat => translate('failed_to_start_chat');
  String get continueShopping => translate('continue_shopping');

  // Cart page
  String get failedToLoadCart => translate('failed_to_load_cart');
  String get pleaseLogInToViewCart => translate('please_log_in_to_view_cart');
  String get errorLoadingCart => translate('error_loading_cart');
  String get retry => translate('retry');
  String get ordersCount => translate('orders_count');
  String get itemsCount => translate('items_count');
  String get addSomeItemsToGetStarted => translate('add_some_items_to_get_started');
  String get orderIdLabel => translate('order_id_label');
  String get pickup => translate('pickup');
  String get itemRemovedFromCart => translate('item_removed_from_cart');
  String get failedToRemoveItem => translate('failed_to_remove_item');
  String get errorRemovingItem => translate('error_removing_item');
  String get quantityUpdated => translate('quantity_updated');
  String get failedToUpdateQuantity => translate('failed_to_update_quantity');
  String get errorUpdatingQuantity => translate('error_updating_quantity');
  String get unknownStore => translate('unknown_store');
  String get unknownItem => translate('unknown_item');

  // Checkout page
  String get buyerInformation => translate('buyer_information');
  String get fullName => translate('full_name');
  String get emailAddress => translate('email_address');
  String get mobileNumberOptional => translate('mobile_number_optional');
  String get pleaseEnterName => translate('please_enter_name');
  String get pleaseEnterEmail => translate('please_enter_email');
  String get pleaseEnterValidEmail => translate('please_enter_valid_email');
  String get pleaseEnterCity => translate('please_enter_city');
  String get pleaseEnterAddress => translate('please_enter_address');
  String get creditDebitCardMoyasar => translate('credit_debit_card_moyasar');
  String get cardPayment => translate('card_payment');
  String get totalAmount => translate('total_amount');
  String get qtyLabel => translate('qty_label');
  String get orderPlacedSuccessMsg => translate('order_placed_success_msg');
  String get failedToCompleteCheckout => translate('failed_to_complete_checkout');
  String get errorProcessingCheckout => translate('error_processing_checkout');
  String get missingCheckoutSession => translate('missing_checkout_session');
  String get paymentSuccessfulOrderPlaced => translate('payment_successful_order_placed');
  String get failedToFinalizeOrder => translate('failed_to_finalize_order');
  String get paymentVerificationFailed => translate('payment_verification_failed');
  String get paymentFailedTryAgain => translate('payment_failed_try_again');
  String get checkoutPayment => translate('checkout_payment');

  // My Orders page
  String get inProgress => translate('in_progress');
  String get completed => translate('completed');
  String get canceled => translate('canceled');
  String get errorLoadingOrders => translate('error_loading_orders');
  String get noOrdersInProgress => translate('no_orders_in_progress');
  String get yourActiveOrdersWillAppearHere => translate('your_active_orders_will_appear_here');
  String get noCompletedOrders => translate('no_completed_orders');
  String get noCanceledOrders => translate('no_canceled_orders');
  String get unknownDate => translate('unknown_date');
  String get invalidDate => translate('invalid_date');
  String get unknownProduct => translate('unknown_product');
  String get product => translate('product');

  // Order detail page
  String get orderIdRequired => translate('order_id_required');
  String get noAuthToken => translate('no_auth_token');
  String get failedToLoadOrderDetails => translate('failed_to_load_order_details');
  String get goBack => translate('go_back');
  String get orderNotFound => translate('order_not_found');
  String get printOrder => translate('print_order');
  String get trackOrder => translate('track_order');
  String get orderItems => translate('order_items');
  String get noItemsInOrder => translate('no_items_in_order');
  String get sellerLabel => translate('seller_label');
  String get conditionLabel => translate('condition_label');
  String get estDelivery => translate('est_delivery');
  String get deliveryConfirmedSuccess => translate('delivery_confirmed_success');
  String get failedToConfirmDelivery => translate('failed_to_confirm_delivery');
  String get alreadyReviewed => translate('already_reviewed');
  String get rateAndReview => translate('rate_and_review');
  String get pleaseSelectRating => translate('please_select_rating');
  String get reviewSubmittedSuccess => translate('review_submitted_success');
  String get failedToSubmitReview => translate('failed_to_submit_review');
  String get confirmDelivery => translate('confirm_delivery');
  String get contactSupport => translate('contact_support');
  String get cancelOrder => translate('cancel_order');
  String get rateTheOrders => translate('rate_the_orders');
  String get writeReviewOptional => translate('write_review_optional');
  String get noShippingAddress => translate('no_shipping_address');
  String get paymentInformation => translate('payment_information');
  String get orderStatusCompleted => translate('order_status_completed');
  String get orderStatusShipped => translate('order_status_shipped');
  String get orderStatusProcessing => translate('order_status_processing');
  String get orderStatusPending => translate('order_status_pending');
  String get free => translate('free');
  String get tax => translate('tax');
  String get alreadyReviewedRating => translate('already_reviewed_rating');

  // Shipping page
  String get receivingMethod => translate('receiving_method');
  String get orderReview => translate('order_review');
  String get itemsInCart => translate('items_in_cart');
  String get discountCodes => translate('discount_codes');
  String get billingSummary => translate('billing_summary');
  String get pleaseLogInToPlaceOrder => translate('please_log_in_to_place_order');
  String get placingYourOrder => translate('placing_your_order');
  String get failedToPlaceOrder => translate('failed_to_place_order');
  String get errorPlacingOrder => translate('error_placing_order');
  String get nameLabel => translate('name_label');
  String get phoneNumberLabel => translate('phone_number_label');
  String get region => translate('region');
  String get buildingNumber => translate('building_number');
  String get street => translate('street');
  String get cardNumber => translate('card_number');
  String get zipPostalCode => translate('zip_postal_code');
  String get cardSecurityCode => translate('card_security_code');
  String get installmentServiceFrom => translate('installment_service_from');
  String get whatIsThis => translate('what_is_this');
  String get paymentSecurityNotice => translate('payment_security_notice');
  String get enterCouponCode => translate('enter_coupon_code');
  String get noItemsInCart => translate('no_items_in_cart');
  String get discount => translate('discount');
  String get pleaseAcknowledgePrivacyTerms => translate('please_acknowledge_privacy_terms');
  String get privacyTermsPolicy => translate('privacy_terms_policy');
  String get cartIsEmpty => translate('cart_is_empty');
  String get removeItem => translate('remove_item');
  String get removeItemConfirm => translate('remove_item_confirm');
  String get goodGame => translate('good_game');
  String get securityCheckout => translate('security_checkout');
  String get addressLabel => translate('address_label');

  // Favorites page
  String get myFavorites => translate('my_favorites');
  String get noItemsInFavorites => translate('no_items_in_favorites');
  String get goToHomePage => translate('go_to_home_page');
  String get failedToLoadFavorites => translate('failed_to_load_favorites');
  String get locationNotSpecified => translate('location_not_specified');
  String get favoriteOne => translate('favorite_one');
  String get favoritesMany => translate('favorites_many');

  // Messages / Chat list page
  String get failedToLoadChats => translate('failed_to_load_chats');
  String get noConversationsYet => translate('no_conversations_yet');
  String get startChattingWithSellers => translate('start_chatting_with_sellers');
  String get unknownUser => translate('unknown_user');
  String get yesterday => translate('yesterday');
  String get noMessages => translate('no_messages');

  // Chat detail page
  String get chat => translate('chat');
  String get chatNotAvailable => translate('chat_not_available');
  String get failedToLoadMessages => translate('failed_to_load_messages');
  String get failedToSendMessage => translate('failed_to_send_message');
  String get askAbout => translate('ask_about');
  String get aboutLabel => translate('about_label');
  String get typeMessage => translate('type_message');
  String get send => translate('send');
  String get startConversation => translate('start_conversation');

  // Products
  String get products => translate('products');
  String get productDetails => translate('product_details');
  String get price => translate('price');
  String get addToCart => translate('add_to_cart');
  String get buyNow => translate('buy_now');
  String get description => translate('description');
  String get specifications => translate('specifications');
  String get reviews => translate('reviews');
  String get addReview => translate('add_review');
  String get noReviews => translate('no_reviews');
  
  // Cart
  String get myCart => translate('my_cart');
  String get emptyCart => translate('empty_cart');
  String get total => translate('total');
  String get subtotal => translate('subtotal');
  String get shipping => translate('shipping');
  String get checkout => translate('checkout');
  String get orderSummary => translate('order_summary');
  String get continueLabel => translate('continue');
  String get remove => translate('remove');
  String get quantity => translate('quantity');
  
  // Orders
  String get myOrders => translate('my_orders');
  String get orderDetails => translate('order_details');
  String get orderId => translate('order_id');
  String get orderDate => translate('order_date');
  String get orderStatus => translate('order_status');
  String get pending => translate('pending');
  String get processing => translate('processing');
  String get shipped => translate('shipped');
  String get delivered => translate('delivered');
  String get cancelled => translate('cancelled');
  
  // Profile
  String get myProfile => translate('my_profile');
  String get editProfile => translate('edit_profile');
  String get changePassword => translate('change_password');
  String get myAds => translate('my_ads');
  String get newAd => translate('new_ad');
  String get editAd => translate('edit_ad');
  
  // Settings
  String get language => translate('language');
  String get theme => translate('theme');
  String get darkMode => translate('dark_mode');
  String get lightMode => translate('light_mode');
  String get systemDefault => translate('system_default');
  String get english => translate('english');
  String get arabic => translate('arabic');
  
  // Actions
  String get action => translate('action');
  String get viewAll => translate('view_all');
  String get add => translate('add');
  String get update => translate('update');
  String get view => translate('view');
  
  // Game Store
  String get gameStore => translate('game_store');
  String get storeDetails => translate('store_details');
  String get allProducts => translate('all_products');
  String get bestSelling => translate('best_selling');
  
  // Checkout
  String get shippingInformation => translate('shipping_information');
  String get paymentMethod => translate('payment_method');
  String get confirmOrder => translate('confirm_order');
  String get address => translate('address');
  String get city => translate('city');
  String get country => translate('country');
  String get phone => translate('phone');
  String get postalCode => translate('postal_code');
  
  // Success
  String get orderPlaced => translate('order_placed');
  String get thankYou => translate('thank_you');
  
  // Trader
  String get dashboard => translate('dashboard');
  String get traderProducts => translate('trader_products');
  String get traderOrders => translate('trader_orders');
  String get traderWallet => translate('trader_wallet');
  String get traderChat => translate('trader_chat');
  String get traderProfile => translate('trader_profile');
  String get traderSettings => translate('trader_settings');
  String get traderReports => translate('trader_reports');
  String get newProduct => translate('new_product');
  String get salesReports => translate('sales_reports');
  String get ourProducts => translate('our_products');

  // General
  String get welcome => translate('welcome');
  String get goodbye => translate('goodbye');
  String get pleaseWait => translate('please_wait');
  String get somethingWentWrong => translate('something_went_wrong');
  String get tryAgain => translate('try_again');
  String get noData => translate('no_data');

  // Profile page
  String get failedToLoadProfile => translate('failed_to_load_profile');
  String get profileUpdatedSuccessfully => translate('profile_updated_successfully');
  String get failedToUpdateProfile => translate('failed_to_update_profile');
  String get failedToPickImageCamera => translate('failed_to_pick_image_camera');
  String get failedToPickImageGallery => translate('failed_to_pick_image_gallery');
  String get selectProfilePicture => translate('select_profile_picture');
  String get camera => translate('camera');
  String get gallery => translate('gallery');
  String get shippingInfoUpdatedSuccessfully => translate('shipping_info_updated_successfully');
  String get failedToUpdateShippingInfo => translate('failed_to_update_shipping_info');
  String get bankingInfoUpdatedSuccessfully => translate('banking_info_updated_successfully');
  String get failedToUpdateBankingInfo => translate('failed_to_update_banking_info');
  String get profilePictureUpdatedSuccessfully => translate('profile_picture_updated_successfully');
  String get failedToUpdateProfilePicture => translate('failed_to_update_profile_picture');
  String get changeAvatarConfirm => translate('change_avatar_confirm');
  String get changeAvatarDescription => translate('change_avatar_description');
  String get notSet => translate('not_set');
  String get accountNumber => translate('account_number');
  String get accountHolderName => translate('account_holder_name');
  String get ibanNumber => translate('iban_number');
  String get privacySetting => translate('privacy_setting');
  String get avatars => translate('avatars');
  String get personalInfo => translate('personal_info');
  String get bankingInfo => translate('banking_info');
  String get district => translate('district');
  String get bankName => translate('bank_name');

  // Wallet page
  String get myWallet => translate('my_wallet');
  String get failedToLoadWalletData => translate('failed_to_load_wallet_data');
  String get withdrawalRequestSubmitted => translate('withdrawal_request_submitted');
  String get failedToRequestWithdrawal => translate('failed_to_request_withdrawal');
  String get pleaseEnterValidAmount => translate('please_enter_valid_amount');
  String get walletDeposit => translate('wallet_deposit');
  String get failedToStartDeposit => translate('failed_to_start_deposit');
  String get depositSuccessful => translate('deposit_successful');
  String get depositVerificationFailed => translate('deposit_verification_failed');
  String get depositPaymentFailed => translate('deposit_payment_failed');
  String get loadingWalletData => translate('loading_wallet_data');
  String get confirmation => translate('confirmation');
  String get submitProfitRequestMessage => translate('submit_profit_request_message');
  String get submitRequest => translate('submit_request');
  String get yourProfit => translate('your_profit');
  String get numberOfOrders => translate('number_of_orders');
  String get numberReceived => translate('number_received');
  String get requestWithdraw => translate('request_withdraw');
  String get requestWithdrawal => translate('request_withdrawal');
  String get amountSar => translate('amount_sar');
  String get accountCardIban => translate('account_card_iban');
  String get descriptionOptional => translate('description_optional');
  String get continueToPayment => translate('continue_to_payment');
  String get submitRequestLabel => translate('submit_request_label');

  // Reused keys (getters if not elsewhere)
  String get addFunds => translate('add_funds');
  String get transactions => translate('transactions');

  // My Ads page
  String get failedToLoadAds => translate('failed_to_load_ads');
  String get adDeletedSuccessfully => translate('ad_deleted_successfully');
  String get failedToDeleteAd => translate('failed_to_delete_ad');
  String get noActiveAds => translate('no_active_ads');
  String get noActiveAdsMessage => translate('no_active_ads_message');
  String get noInactiveAds => translate('no_inactive_ads');
  String get noInactiveAdsMessage => translate('no_inactive_ads_message');
  String get active => translate('active');
  String get inactive => translate('inactive');
  String get sold => translate('sold');
  String get deleteAd => translate('delete_ad');
  String get deleteAdConfirm => translate('delete_ad_confirm');
  String get postANewAd => translate('post_a_new_ad');
  String get unknown => translate('unknown');
  String timeDaysAgo(String n) => translate('time_days_ago').replaceAll('{n}', n);
  String timeHoursAgo(String n) => translate('time_hours_ago').replaceAll('{n}', n);
  String timeMinutesAgo(String n) => translate('time_minutes_ago').replaceAll('{n}', n);
  String get shippingSeller => translate('shipping_seller');

  // Trader dashboard
  String get welcomeBackStore => translate('welcome_back_store');
  String get storeActivitySubtitle => translate('store_activity_subtitle');
  String get profitReceiveWhenSold => translate('profit_receive_when_sold');
  String get recentActivity => translate('recent_activity');
  String get noRecentActivity => translate('no_recent_activity');
  String get quickActions => translate('quick_actions');
  String get addNewProduct => translate('add_new_product');
  String get listNewGame => translate('list_new_game');
  String get viewOrders => translate('view_orders');
  String get manageOrders => translate('manage_orders');
  String get checkWallet => translate('check_wallet');
  String get viewEarnings => translate('view_earnings');
  String get activity => translate('activity');
  String get periodWeek => translate('period_week');
  String get periodMonth => translate('period_month');
  String get periodQuarter => translate('period_quarter');
  String get periodYear => translate('period_year');

  // Trader products
  String get deleteProduct => translate('delete_product');
  String get deleteProductConfirm => translate('delete_product_confirm');
  String get productDeletedSuccessfully => translate('product_deleted_successfully');
  String get failedToDeleteProduct => translate('failed_to_delete_product');
  String get productStatusUpdated => translate('product_status_updated');
  String get failedToUpdateStatus => translate('failed_to_update_status');
  String get browseProductsSubtitle => translate('browse_products_subtitle');
  String get allItems => translate('all_items');
  String get noProductsFound => translate('no_products_found');
  String get loadMore => translate('load_more');
  String get viewDetails => translate('view_details');
  String get deactivate => translate('deactivate');
  String get activate => translate('activate');
  String get close => translate('close');

  // Trader orders
  String get ordersSubtitle => translate('orders_subtitle');
  String get noOrdersFound => translate('no_orders_found');
  String get orderStatusUpdated => translate('order_status_updated');
  String get failedToUpdateOrder => translate('failed_to_update_order');
  String get customer => translate('customer');
  String get more => translate('more');

  // Trader wallet
  String get manageEarningsWithdrawals => translate('manage_earnings_withdrawals');
  String get availableBalance => translate('available_balance');
  String get pendingBalance => translate('pending_balance');
  String get recentTransactions => translate('recent_transactions');
  String get noTransactionsFound => translate('no_transactions_found');
  String get withdrawFunds => translate('withdraw_funds');

  // Sales reports
  String get salesReportsAnalytics => translate('sales_reports_analytics');
  String get overview => translate('overview');
  String get productPerformance => translate('product_performance');
  String get trends => translate('trends');
  String get totalRevenue => translate('total_revenue');
  String get totalProfit => translate('total_profit');
  String get totalOrders => translate('total_orders');
  String get avgOrderValue => translate('avg_order_value');
  String get dailySalesBreakdown => translate('daily_sales_breakdown');
  String get noDataAvailable => translate('no_data_available');

  // Trader chat
  String get noCustomerMessagesYet => translate('no_customer_messages_yet');
  String get noMessagesYet => translate('no_messages_yet');

  // Trader profile
  String get manageTraderProfile => translate('manage_trader_profile');
  String get profileInformation => translate('profile_information');
  String get storeDescription => translate('store_description');
  String get bankAccountDetails => translate('bank_account_details');
  String get swiftCodeLabel => translate('swift_code_label');
  String get required => translate('required');
  String get currentPassword => translate('current_password');
  String get passwordsDoNotMatch => translate('passwords_do_not_match');
  String get passwordTooWeak => translate('password_too_weak');
  String get passwordChangedSuccessfully => translate('password_changed_successfully');
  String get confirmNewPassword => translate('confirm_new_password');
  String get manageAccountSettings => translate('manage_account_settings');
  String get customerInformation => translate('customer_information');
  String get markAsProcessing => translate('mark_as_processing');
  String get markAsCompleted => translate('mark_as_completed');
  String get failedToLoadCategories => translate('failed_to_load_categories');
  String get pleaseSelectCategory => translate('please_select_category');
  String get pleaseSelectPlatform => translate('please_select_platform');
  String get productCreatedSuccessfully => translate('product_created_successfully');
  String get productUpdatedSuccessfully => translate('product_updated_successfully');
  String get failedToCreateProduct => translate('failed_to_create_product');
  String get failedToUpdateProduct => translate('failed_to_update_product');
  String get failedToPickImages => translate('failed_to_pick_images');
  String get itemName => translate('item_name');
  String get saveDraft => translate('save_draft');
  String get editProduct => translate('edit_product');
  String get sendForAdminReview => translate('send_for_admin_review');
  String get productImages => translate('product_images');
  String get tapToAddImages => translate('tap_to_add_images');
  String get noNotifications => translate('no_notifications');
  String get markAllRead => translate('mark_all_read');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
