#include "Question.h"

void Question:: set_answer(string ans) {     
    if (ans.empty()) {
        blank++;
        answer = 0;
    }
    else if (ans == to_string(correct_answer)) {
        correct++;
        answer = stoi(ans);
    }
    else {
        incorrect++;
        answer = stoi(ans);
    }
}
void Question::removeAnswer(){
    if (answer == 0){
        blank--;
    }
    else if (answer == correct_answer){
        correct--;
    }
    else{
        incorrect--;
    }
}
void Question :: printQuestion(int question_number) const {
    cout << question_number << ") " << question_text << endl;
    for (size_t i = 0; i < options.size(); ++i) {
        cout << "\t" << i+1 << ". " << options[i];
        if (answer == i+1) {
            cout << " <-";
        }
        cout << endl;
    }
}
int Question:: getPriority(){
    priority= 3*incorrect + 1*blank -2*correct;
    return priority;
}
int Question:: getAnswerResult() const { 
    if (answer == correct_answer) {
        return 1;
    } else if (answer == 0) {
        return 0;
    } else {
        return -1;
    }  
}

void Question::write_question(const string& dataline) {
    stringstream data(dataline);
    string item;
    getline(data, question_text, ',');
    options.resize(4);
    for (int i = 0; i < 4; ++i) {
        getline(data, options[i], ',');
    }
    getline(data, item, ',');
    correct_answer = stoi(item);
    getline(data, difficulty, ',');
    getline(data, topic, ',');
}