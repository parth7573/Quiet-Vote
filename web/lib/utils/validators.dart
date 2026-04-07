class Validators {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }
    
    return null;
  }
  
  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    
    return null;
  }
  
  // Name validation
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    
    return null;
  }
  
  // Poll title validation
  static String? validatePollTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Poll title is required';
    }
    
    if (value.length < 5) {
      return 'Poll title must be at least 5 characters';
    }
    
    if (value.length > 200) {
      return 'Poll title must be less than 200 characters';
    }
    
    return null;
  }
  
  // Poll option validation
  static String? validatePollOption(String? value) {
    if (value == null || value.isEmpty) {
      return 'Option cannot be empty';
    }
    
    if (value.length > 100) {
      return 'Option must be less than 100 characters';
    }
    
    return null;
  }
  
  // Poll code validation
  static String? validatePollCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Poll code is required';
    }
    
    if (value.length != 6) {
      return 'Poll code must be 6 characters';
    }
    
    final codeRegex = RegExp(r'^[A-Z0-9]{6}$');
    if (!codeRegex.hasMatch(value.toUpperCase())) {
      return 'Invalid poll code format';
    }
    
    return null;
  }
  
  // Confirm password validation
  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    
    if (value != password) {
      return 'Passwords do not match';
    }
    
    return null;
  }
}
