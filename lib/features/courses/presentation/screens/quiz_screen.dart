import 'package:flutter/material.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/courses/data/models/quiz_answer_payload.dart';
import 'package:claudsoft_app/features/courses/data/models/quiz_model.dart';
import 'package:claudsoft_app/shared/widgets/custom_button.dart';

/// Quiz screen for taking quizzes
class QuizScreen extends StatefulWidget {
  final QuizEntity quiz;
  final String courseTitle;
  /// عند التسليم عبر Laravel API (`POST .../submit`).
  final String? serverAttemptId;
  final CoursesRepository? coursesRepository;

  const QuizScreen({
    super.key,
    required this.quiz,
    required this.courseTitle,
    this.serverAttemptId,
    this.coursesRepository,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Map<String, dynamic> _answers = {};
  int _currentQuestionIndex = 0;
  bool _showResults = false;
  QuizResult? _result;
  bool _submitting = false;

  QuestionEntity get _currentQuestion => widget.quiz.questions[_currentQuestionIndex];

  bool get _serverMode =>
      widget.serverAttemptId != null &&
      widget.serverAttemptId!.isNotEmpty &&
      widget.coursesRepository != null;

  bool _questionAnswered(QuestionEntity q) {
    if (q.isUnsupported) return true;
    return _answers.containsKey(q.id);
  }

  bool get _canFinishQuiz {
    for (final q in widget.quiz.questions) {
      if (!_questionAnswered(q)) return false;
    }
    return true;
  }

  void _answerQuestion(dynamic answer) {
    setState(() {
      _answers[_currentQuestion.id] = answer;
    });
  }

  bool _isAnswerCorrect(QuestionEntity question, dynamic userAnswer) {
    if (question.correctAnswer == null) return false;
    if (question.type == QuestionType.multipleChoice) {
      final correct = List<String>.from(question.correctAnswer);
      final user = List<String>.from(userAnswer);
      correct.sort();
      user.sort();
      return correct.toString() == user.toString();
    } else if (question.type == QuestionType.ordering) {
      final correct = List<String>.from(question.correctAnswer);
      final user = List<String>.from(userAnswer);
      return correct.toString() == user.toString();
    }
    return userAnswer.toString() == question.correctAnswer.toString();
  }

  Future<void> _submitQuiz() async {
    if (_serverMode) {
      await _submitToServer();
      return;
    }

    int correctCount = 0;
    final questionResults = <QuestionResult>[];

    for (final question in widget.quiz.questions) {
      final userAnswer = _answers[question.id];
      final isCorrect = userAnswer != null && _isAnswerCorrect(question, userAnswer);
      if (isCorrect) correctCount++;
      questionResults.add(QuestionResult(
        question: question,
        userAnswer: userAnswer,
        isCorrect: isCorrect,
      ));
    }

    setState(() {
      _result = QuizResult(
        quizId: widget.quiz.id,
        totalQuestions: widget.quiz.questions.length,
        correctAnswers: correctCount,
        questionResults: questionResults,
      );
      _showResults = true;
    });
  }

  Future<void> _submitToServer() async {
    setState(() => _submitting = true);
    final repo = widget.coursesRepository!;
    final attemptId = widget.serverAttemptId!;
    final answers = <String, dynamic>{};

    for (final q in widget.quiz.questions) {
      if (q.isUnsupported) continue;
      final rawAnswer = _answers[q.id];
      if (rawAnswer == null) continue;
      final payload = QuizAnswerPayloadBuilder.build(q, rawAnswer);
      if (payload != null) {
        // Ensure payload is a plain Map that JSON can serialize
        if (payload is Map) {
          final plainMap = <String, dynamic>{};
          for (final entry in payload.entries) {
            plainMap[entry.key.toString()] = entry.value;
          }
          answers[q.id] = plainMap;
        } else {
          answers[q.id] = payload;
        }
      }
    }

    final result = await repo.submitQuiz(attemptId, answers);
    if (!mounted) return;

    result.when(
      success: (data) {
        final byQ = {for (final g in data.questionGrades) g.questionId: g};
        final questionResults = <QuestionResult>[];
        for (final q in widget.quiz.questions) {
          final qid = int.tryParse(q.id);
          final g = qid != null ? byQ[qid] : null;
          final isCorrect = g?.isCorrect ?? false;
          questionResults.add(QuestionResult(
            question: q,
            userAnswer: _answers[q.id],
            isCorrect: isCorrect,
          ));
        }
        final correctCount =
            questionResults.where((r) => r.isCorrect).length;

        setState(() {
          _result = QuizResult(
            quizId: widget.quiz.id,
            totalQuestions: widget.quiz.questions.length,
            correctAnswers: correctCount,
            questionResults: questionResults,
            serverGrading: true,
            serverPercentageScore: data.percentageScore,
            serverTotalScore: data.totalScore,
            serverMaxScore: data.maxScore,
            serverPassed: data.passed,
          );
          _showResults = true;
          _submitting = false;
        });
      },
      error: (message) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showResults && _result != null) {
      return _buildResultsScreen();
    }
    return _buildQuestionScreen();
  }

  Widget _buildQuestionScreen() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz.title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Progress indicator
          LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / widget.quiz.questions.length,
            backgroundColor: colorScheme.primaryContainer.withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
          ),

          // Question counter
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'السؤال ${_currentQuestionIndex + 1} من ${widget.quiz.questions.length}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getQuestionTypeColor(_currentQuestion.type).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    _getQuestionTypeName(_currentQuestion.type),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: _getQuestionTypeColor(_currentQuestion.type),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // المحتوى + أزرار التنقل مباشرة تحت السؤال (ضمن التمرير)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Question text
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      _currentQuestion.questionText,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Question options
                  _buildQuestionOptions(),

                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: colorScheme.outlineVariant.withOpacity(0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (_currentQuestionIndex > 0)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _currentQuestionIndex--;
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: const Text('السابق'),
                            ),
                          ),
                        if (_currentQuestionIndex > 0)
                          const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: _currentQuestionIndex <
                                  widget.quiz.questions.length - 1
                              ? ElevatedButton(
                                  onPressed: _questionAnswered(_currentQuestion)
                                      ? () {
                                          setState(() {
                                            _currentQuestionIndex++;
                                          });
                                        }
                                      : null,
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                  child: const Text('التالي'),
                                )
                              : ElevatedButton(
                                  onPressed: _canFinishQuiz && !_submitting
                                      ? () => _submitQuiz()
                                      : null,
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    backgroundColor: Colors.purple,
                                  ),
                                  child: _submitting
                                      ? const SizedBox(
                                          height: 22,
                                          width: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text('إنهاء الاختبار'),
                                ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.paddingOf(context).bottom + 12,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionOptions() {
    switch (_currentQuestion.type) {
      case QuestionType.trueFalse:
        if (_serverMode && _currentQuestion.optionIds.length >= 2) {
          return _buildSingleChoiceOptions();
        }
        return _buildTrueFalseOptions();
      case QuestionType.singleChoice:
        return _buildSingleChoiceOptions();
      case QuestionType.multipleChoice:
        return _buildMultipleChoiceOptions();
      case QuestionType.ordering:
        if (_serverMode && _currentQuestion.optionIds.isNotEmpty) {
          return _buildOrderingOptionsServer();
        }
        return _buildOrderingOptions();
      case QuestionType.fillBlank:
        return _buildFillBlankOptions();
      case QuestionType.matching:
        return _buildMatchingOptions();
      case QuestionType.unsupported:
        return _buildUnsupportedQuestion();
    }
  }

  Widget _buildUnsupportedQuestion() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        'هذا النوع من الأسئلة غير مدعوم في التطبيق. سيتم تخطي الإجابة لهذا السؤال عند التسليم.',
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }

  Widget _buildTrueFalseOptions() {
    final theme = Theme.of(context);
    final currentAnswer = _answers[_currentQuestion.id] as bool?;

    return Column(
      children: [
        _buildOptionButton(
          label: 'صحيح',
          isSelected: currentAnswer == true,
          color: Colors.green,
          onTap: () => _answerQuestion(true),
        ),
        const SizedBox(height: 12),
        _buildOptionButton(
          label: 'خطأ',
          isSelected: currentAnswer == false,
          color: Colors.red,
          onTap: () => _answerQuestion(false),
        ),
      ],
    );
  }

  Widget _buildSingleChoiceOptions() {
    final currentAnswer = _answers[_currentQuestion.id] as int?;

    return Column(
      children: [
        for (int i = 0; i < _currentQuestion.options.length; i++) ...[
          _buildRadioOption(
            index: i,
            label: _currentQuestion.options[i],
            selectedIndex: currentAnswer,
            onSelect: () => _answerQuestion(i),
          ),
          if (i < _currentQuestion.options.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildMultipleChoiceOptions() {
    final currentAnswer = _answers[_currentQuestion.id] as List<String>?;
    final selectedIndices = currentAnswer ?? [];

    return Column(
      children: [
        for (int i = 0; i < _currentQuestion.options.length; i++) ...[
          _buildCheckboxOption(
            index: i,
            label: _currentQuestion.options[i],
            isSelected: selectedIndices.contains(i.toString()),
            onTap: () {
              final newAnswer = List<String>.from(selectedIndices);
              final idxStr = i.toString();
              if (newAnswer.contains(idxStr)) {
                newAnswer.remove(idxStr);
              } else {
                newAnswer.add(idxStr);
              }
              _answerQuestion(newAnswer);
            },
          ),
          if (i < _currentQuestion.options.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildOrderingOptions() {
    final currentAnswer = _answers[_currentQuestion.id] as List<String>?;
    final orderedItems = currentAnswer ?? List.generate(
      _currentQuestion.options.length,
      (i) => _currentQuestion.options[i],
    );

    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: orderedItems.length,
      proxyDecorator: (child, index, animation) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final double elevation = Tween<double>(begin: 0, end: 6)
                .animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                ))
                .value;
            return Material(
              elevation: elevation,
              borderRadius: BorderRadius.circular(5),
              color: Colors.transparent,
              shadowColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
              child: child,
            );
          },
          child: child,
        );
      },
      onReorder: (oldIndex, newIndex) {
        if (newIndex > oldIndex) newIndex--;
        final item = orderedItems.removeAt(oldIndex);
        orderedItems.insert(newIndex, item);
        setState(() {
          _answers[_currentQuestion.id] = List<String>.from(orderedItems);
        });
      },
      itemBuilder: (context, index) {
        return Container(
          key: ValueKey('${_currentQuestion.id}_order_$index'),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  orderedItems[index],
                  style: Theme.of(context).textTheme.bodyMedium,
                  textDirection: TextDirection.rtl,
                ),
              ),
              const Icon(Icons.drag_handle, color: Colors.grey),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrderingOptionsServer() {
    final q = _currentQuestion;
    var order = (_answers[q.id] as List<int>?)?.toList() ??
        List<int>.from(q.optionIds);

    String labelForId(int id) {
      final idx = q.optionIds.indexOf(id);
      if (idx >= 0 && idx < q.options.length) return q.options[idx];
      return '';
    }

    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: order.length,
      proxyDecorator: (child, index, animation) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final double elevation = Tween<double>(begin: 0, end: 6)
                .animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                ))
                .value;
            return Material(
              elevation: elevation,
              borderRadius: BorderRadius.circular(5),
              color: Colors.transparent,
              shadowColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
              child: child,
            );
          },
          child: child,
        );
      },
      onReorder: (oldIndex, newIndex) {
        if (newIndex > oldIndex) newIndex--;
        final item = order.removeAt(oldIndex);
        order.insert(newIndex, item);
        setState(() {
          _answers[q.id] = List<int>.from(order);
        });
      },
      itemBuilder: (context, index) {
        final id = order[index];
        return Container(
          key: ValueKey('${q.id}_ord_$id'),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  labelForId(id),
                  style: Theme.of(context).textTheme.bodyMedium,
                  textDirection: TextDirection.rtl,
                ),
              ),
              const Icon(Icons.drag_handle, color: Colors.grey),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFillBlankOptions() {
    final currentAnswer = _answers[_currentQuestion.id] as String? ?? '';
    final api = _currentQuestion.apiQuestionType;
    final numericKeyboard = api == 'numerical' || api == 'calculated';

    return TextField(
      key: ValueKey('${_currentQuestion.id}_fill'),
      controller: TextEditingController(text: currentAnswer),
      keyboardType:
          numericKeyboard ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      decoration: InputDecoration(
        hintText: 'اكتب إجابتك هنا...',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
        ),
        filled: true,
        fillColor: Theme.of(context).cardColor,
      ),
      textAlign: TextAlign.right,
      onChanged: (value) => _answerQuestion(value),
    );
  }

  Widget _buildMatchingOptions() {
    final question = _currentQuestion;
    final rightOptions = question.matchingRightOptions;
    final currentAnswer = (_answers[question.id] as Map<int, String>?) ?? {};
    final colorScheme = Theme.of(context).colorScheme;

    if (rightOptions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8),
        child: Text(
          'لا توجد خيارات مطابقة متاحة.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < question.options.length; i++) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: colorScheme.outlineVariant.withOpacity(0.5),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    question.options[i],
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                    textAlign: TextAlign.right,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: const Icon(Icons.arrow_forward, size: 20),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 140,
                  child: DropdownButtonFormField<String>(
                    value: currentAnswer[i],
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: colorScheme.surface,
                    ),
                    hint: const Text('اختر', textAlign: TextAlign.center),
                    isExpanded: true,
                    items: rightOptions.map((option) {
                      return DropdownMenuItem<String>(
                        value: option,
                        child: Text(
                          option,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        final newAnswer = Map<int, String>.from(currentAnswer);
                        newAnswer[i] = value;
                        _answerQuestion(newAnswer);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildOptionButton({
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : theme.cardColor,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: isSelected ? color : theme.colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              color: isSelected ? color : theme.colorScheme.onSurface,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRadioOption({
    required int index,
    required String label,
    required int? selectedIndex,
    required VoidCallback onSelect,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = selectedIndex == index;

    return InkWell(
      onTap: onSelect,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary.withOpacity(0.1) : theme.cardColor,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Radio<int>(
              value: index,
              groupValue: selectedIndex,
              onChanged: (_) => onSelect(),
            ),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isSelected ? colorScheme.primary : colorScheme.onSurface,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckboxOption({
    required int index,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.1) : theme.cardColor,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: isSelected ? Colors.blue : colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Checkbox(
              value: isSelected,
              onChanged: (_) => onTap(),
            ),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isSelected ? Colors.blue : colorScheme.onSurface,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsScreen() {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('نتائج الاختبار'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Score card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _result!.scorePercentage >= 50
                      ? [Colors.green.shade400, Colors.green.shade600]
                      : [Colors.red.shade400, Colors.red.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Column(
                children: [
                  Icon(
                    _result!.scorePercentage >= 50
                        ? Icons.check_circle
                        : Icons.cancel,
                    size: 64,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${_result!.scorePercentage.toStringAsFixed(0)}%',
                    style: theme.textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _result!.serverGrading &&
                            _result!.serverTotalScore != null &&
                            _result!.serverMaxScore != null
                        ? '${_result!.serverTotalScore!.toStringAsFixed(1)} من ${_result!.serverMaxScore!.toStringAsFixed(1)}'
                        : '${_result!.correctAnswers} من ${_result!.totalQuestions} إجابة صحيحة',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Questions review
            Text(
              'مراجعة الأسئلة',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            for (int i = 0; i < _result!.questionResults.length; i++) ...[
              _buildQuestionResultCard(_result!.questionResults[i], i + 1),
              const SizedBox(height: 12),
            ],

            const SizedBox(height: 16),

            CustomButton(
              text: 'العودة للدورة',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionResultCard(QuestionResult result, int number) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: result.isCorrect
              ? Colors.green.withOpacity(0.3)
              : Colors.red.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: result.isCorrect ? Colors.green : Colors.red,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Center(
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  result.question.questionText,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                result.isCorrect ? Icons.check_circle : Icons.cancel,
                color: result.isCorrect ? Colors.green : Colors.red,
              ),
            ],
          ),
          if (!result.isCorrect &&
              (_result?.serverGrading ?? false) &&
              result.userAnswer != null) ...[
            const SizedBox(height: 8),
            Text(
              'إجابتك: ${_getAnswerText(result.question, result.userAnswer)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.right,
            ),
          ],
          if (!result.isCorrect &&
              !(_result?.serverGrading ?? false)) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check, color: Colors.green, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'الإجابة الصحيحة: ${_getAnswerText(result.question, result.question.correctAnswer)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.green.shade700,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getAnswerText(QuestionEntity question, dynamic answer) {
    switch (question.type) {
      case QuestionType.trueFalse:
        return answer == true ? 'صحيح' : 'خطأ';
      case QuestionType.singleChoice:
        if (answer is int &&
            answer >= 0 &&
            answer < question.options.length) {
          return question.options[answer];
        }
        return answer?.toString() ?? '';
      case QuestionType.multipleChoice:
        if (answer is List<String>) {
          return answer
              .map((i) {
                final idx = int.tryParse(i);
                if (idx != null &&
                    idx >= 0 &&
                    idx < question.options.length) {
                  return question.options[idx];
                }
                return '';
              })
              .where((s) => s.isNotEmpty)
              .join(', ');
        }
        return answer?.toString() ?? '';
      case QuestionType.ordering:
        if (answer is List<int> && question.optionIds.isNotEmpty) {
          return answer
              .map((id) {
                final idx = question.optionIds.indexOf(id);
                if (idx >= 0 && idx < question.options.length) {
                  return question.options[idx];
                }
                return '';
              })
              .where((s) => s.isNotEmpty)
              .join(' ← ');
        }
        if (answer is List<String>) {
          return answer.join(' ← ');
        }
        return answer?.toString() ?? '';
      case QuestionType.matching:
        if (answer is Map) {
          final entries = answer.entries.toList();
          return entries.map((e) {
            final key = e.key.toString();
            final value = e.value?.toString() ?? '';
            return '$key → $value';
          }).join('\n');
        }
        return answer?.toString() ?? '';
      case QuestionType.fillBlank:
      case QuestionType.unsupported:
        return answer?.toString() ?? '';
    }
  }

  Color _getQuestionTypeColor(QuestionType type) {
    switch (type) {
      case QuestionType.trueFalse:
        return Colors.blue;
      case QuestionType.singleChoice:
        return Colors.green;
      case QuestionType.multipleChoice:
        return Colors.orange;
      case QuestionType.ordering:
        return Colors.purple;
      case QuestionType.fillBlank:
        return Colors.teal;
      case QuestionType.matching:
        return Colors.indigo;
      case QuestionType.unsupported:
        return Colors.grey;
    }
  }

  String _getQuestionTypeName(QuestionType type) {
    switch (type) {
      case QuestionType.trueFalse:
        return 'صح / خطأ';
      case QuestionType.singleChoice:
        return 'اختيار واحد';
      case QuestionType.multipleChoice:
        return 'اختيار متعدد';
      case QuestionType.ordering:
        return 'ترتيب';
      case QuestionType.fillBlank:
        return 'إكمال';
      case QuestionType.matching:
        return 'مطابقة';
      case QuestionType.unsupported:
        return 'غير مدعوم';
    }
  }
}
