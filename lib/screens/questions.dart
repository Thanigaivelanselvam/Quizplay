import 'package:flutter/material.dart';

class Questions extends StatefulWidget {
  const Questions({super.key});

  @override
  State<Questions> createState() => _QuestionsState();
}

class _QuestionsState extends State<Questions> {
  int _selectedOption = -1; // -1 means no option selected
  int _currentQuestionIndex = 1;
  final int _totalQuestions = 30;

  // Question data
  final String _questionTitle = "Question 1: Number Theory";
  final String _questionText = "What is the greatest number of candies that can be arranged in equal rows if you have 825 red candies and 675 green candies? (Each row must contain only one color).";
  final String _explanation = "GCD(825,675)=75\n(825=3×5²×11, 675=3³×5²),\nSo 825÷75=11 rows and 675÷75=9 rows, no remainder.";

  // Options data
  final List<Map<String, String>> _options = const [
    {"label": "A)", "value": "15"},
    {"label": "B)", "value": "25"},
    {"label": "C)", "value": "75"},
    {"label": "D)", "value": "125"},
  ];

  // Correct answer (for reference)
  final String _correctAnswer = "75";

  void _selectOption(int index) {
    setState(() {
      _selectedOption = index;
    });
  }

  void _goToPreviousQuestion() {
    if (_currentQuestionIndex > 1) {
      setState(() {
        _currentQuestionIndex--;
        _selectedOption = -1; // Reset selection for new question
      });
    }
  }

  void _goToNextQuestion() {
    if (_currentQuestionIndex < _totalQuestions) {
      setState(() {
        _currentQuestionIndex++;
        _selectedOption = -1; // Reset selection for new question
      });
    }
  }

  Color _getOptionBorderColor(int index) {
    if (_selectedOption == index) {
      // If selected option is wrong (just for demo)
      return const Color(0xffFF6B34); // Orange for wrong answer
    }
    return Colors.black12; // Default border
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios,
            size: 18,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xff675b5b),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Questions:",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              " $_currentQuestionIndex/$_totalQuestions",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            children: [
              const SizedBox(height: 10),
              _buildQuestionCard(),
              const SizedBox(height: 5),
              _buildTimer(),
              const SizedBox(height: 20),
              ..._buildOptionsList(),
              const SizedBox(height: 8),
              if (_selectedOption != -1) _buildFeedbackCard(),
              const SizedBox(height: 8),
              if (_selectedOption != -1) _buildExplanation(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildQuestionCard() {
    return Container(
      height: 270,
      width: 350,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(width: 1, color: Colors.black45),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _questionTitle,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _questionText,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimer() {
    return Padding(
      padding: const EdgeInsets.only(left: 270),
      child: Row(
        children: const [
          Icon(Icons.access_time_rounded, size: 25),
          Text(
            " 01:30",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildOptionsList() {
    return _options.asMap().entries.map((entry) {
      final index = entry.key;
      final option = entry.value;
      return Column(
        children: [
          _buildOption(
            index: index,
            label: option["label"]!,
            value: option["value"]!,
            borderColor: _getOptionBorderColor(index),
          ),
          const SizedBox(height: 5),
        ],
      );
    }).toList();
  }

  Widget _buildOption({
    required int index,
    required String label,
    required String value,
    required Color borderColor,
  }) {
    return GestureDetector(
      onTap: () => _selectOption(index),
      child: Card(
        elevation: 2,
        child: Container(
          height: 50,
          width: 350,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              width: index == _selectedOption ? 1.5 : 1,
              color: borderColor,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackCard() {
    return Container(
      height: 80,
      width: 350,
      decoration: BoxDecoration(
        color: const Color(0xff4DD0E1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 5, left: 10),
            child: Row(
              children: [
                Icon(
                  Icons.feedback_outlined,
                  size: 17,
                ),
                Text(
                  " Feedback",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 5, left: 10, right: 10),
            child: Text(
              "Answer is wrong, No problem you are doing well. Take the above topic to solve more problems.",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExplanation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 5, left: 10),
          child: Text(
            "Explanation :",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.black,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 5, left: 10, right: 10),
          child: Text(
            _explanation,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      height: 53,
      width: double.infinity,
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: _goToPreviousQuestion,
            child: Row(
              children: [
                const Icon(
                  Icons.arrow_back_ios,
                  size: 13,
                  color: Colors.purple,
                ),
                const Text(
                  "Previous",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _goToNextQuestion,
            child: Row(
              children: const [
                Text(
                  "Next ",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.purple,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 13,
                  color: Colors.purple,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}