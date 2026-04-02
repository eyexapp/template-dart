class GreetingService {
  String greet([String? name]) {
    final target = (name != null && name.isNotEmpty) ? name : 'World';
    return 'Hello, $target!';
  }
}
