class Question {
  final String question;
  final List<String> answers;
  final int correctAnswerIndex;
  final String category;

  Question({
    required this.question,
    required this.answers,
    required this.correctAnswerIndex,
    required this.category,
  });

  String get correctAnswer => answers[correctAnswerIndex];

  static List<Question> getStaticQuestions() {
    return [
      Question(
        question: "What is 5 + 3?",
        answers: ["6", "8", "10"],
        correctAnswerIndex: 1,
        category: "Math",
      ),
      Question(
        question: "Capital of France?",
        answers: ["London", "Berlin", "Paris"],
        correctAnswerIndex: 2,
        category: "Geography",
      ),
      Question(
        question: "Largest planet?",
        answers: ["Jupiter", "Saturn", "Neptune"],
        correctAnswerIndex: 0,
        category: "Science",
      ),
      Question(
        question: "Author of Romeo & Juliet?",
        answers: ["Dickens", "Shakespeare", "Austen"],
        correctAnswerIndex: 1,
        category: "Literature",
      ),
      Question(
        question: "Speed of light?",
        answers: ["300k km/s", "150k km/s", "450k km/s"],
        correctAnswerIndex: 0,
        category: "Physics",
      ),
      Question(
        question: "Smallest country?",
        answers: ["Monaco", "Vatican", "Nauru"],
        correctAnswerIndex: 1,
        category: "Geography",
      ),
      Question(
        question: "Chemical symbol for Gold?",
        answers: ["Go", "Au", "Gd"],
        correctAnswerIndex: 1,
        category: "Chemistry",
      ),
      Question(
        question: "First man on moon?",
        answers: ["Armstrong", "Aldrin", "Collins"],
        correctAnswerIndex: 0,
        category: "History",
      ),
      Question(
        question: "Longest river?",
        answers: ["Amazon", "Nile", "Mississippi"],
        correctAnswerIndex: 1,
        category: "Geography",
      ),
      Question(
        question: "Inventor of telephone?",
        answers: ["Edison", "Bell", "Tesla"],
        correctAnswerIndex: 1,
        category: "History",
      ),
    ];
  }
}