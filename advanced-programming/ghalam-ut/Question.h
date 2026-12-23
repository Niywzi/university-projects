#ifndef QUESTION_H
#define QUESTION_H
#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <algorithm>
#include <map>
#include <set>

using namespace std;

class Question {
public:
    Question() {}
    int getBlank() const { return blank; }
    int getCorrect() const { return correct; }
    int getIncorrect() const { return incorrect; }
    void set_answer(string ans);
    void removeAnswer();
    void goBackToDefault(){ answer = -1; }
    void printQuestion(int question_number) const ;
    void write_question(const string& dataline);
    int getPriority();
    string getText() const { return question_text; }
    string getTopic() const { return topic; }
    string getDifficulty() const { return difficulty; }
    int getAnswerResult() const ;

private:
    string question_text;
    vector<string> options;
    int correct_answer;
    string difficulty;
    string topic;
    int correct = 0;
    int incorrect = 0;
    int blank = 0;
    int priority = 0;
    int answer = -1;
};
#endif