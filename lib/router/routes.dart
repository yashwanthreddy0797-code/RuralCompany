/// Centralized route paths.
class Routes {
  Routes._();

  static const splash = '/';
  static const home = '/home';
  static const bookings = '/bookings';
  static const activity = '/activity';
  static const account = '/account';

  static const location = '/location';
  static const address = '/address';
  static const addressForm = '/address/form';
  static const services = '/services';
  static const search = '/search';
  static const notSure = '/not-sure';
  static const language = '/language';
  static const help = '/help';

  static String category(String id) => '/category/$id';
  static String service(String id) => '/service/$id';
  static String professional(String id) => '/pro/$id';

  static const problem = '/booking/problem';
  static const serviceLocation = '/booking/location';
  static const dateTime = '/booking/datetime';
  static const professionals = '/booking/professionals';
  static const summary = '/booking/summary';
  static const payment = '/booking/payment';
  static const processing = '/booking/processing';
  static const confirmed = '/booking/confirmed';

  static String track(String id) => '/track/$id';
  static String progress(String id) => '/progress/$id';
  static String charge(String id) => '/charge/$id';
  static String completed(String id) => '/completed/$id';
  static String rating(String id) => '/rating/$id';
  static String bookingDetail(String id) => '/booking-detail/$id';
  static String reschedule(String id) => '/reschedule/$id';
  static const reportIssue = '/report';
}
