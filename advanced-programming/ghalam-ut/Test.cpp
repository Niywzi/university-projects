#include "Test.h"


void Test:: generate_test(vector<Question*> sorted_questions) {
    vector<Subject_template*> subject_templates=test_template->getSubjectTemplates();
    for (int i = 0; i < subject_templates.size(); i++){
        string subject_name = subject_templates[i]->getSubjectName();
        string difficulty = subject_templates[i]->getDifficulty();
        int count = subject_templates[i]->getCount();
        for(int j = 0 ; j < sorted_questions.size(); j++){
            if(sorted_questions[j]->getTopic() == subject_name && sorted_questions[j]->getDifficulty() == difficulty && count > 0){
                questions.push_back(sorted_questions[j]);
                count--;
            }
        }
    }
}
void Test:: findAttendedTopics(){
    vector<Subject_template*> subject_templates = test_template->getSubjectTemplates();
    for (int i = 0; i < subject_templates.size(); i++){
        string subject_name = subject_templates[i]->getSubjectName();
        topic x;
        x.setName(subject_name);
        topics[subject_name] = x;
    }
}
void Test:: sortQuestionsforPrint(){
    sort(questions.begin(), questions.end(), [](Question* a, Question* b) {
        string topic_a = a->getTopic();
        string topic_b = b->getTopic();
        if(topic_a != topic_b){
            return topic_a < topic_b;
        }
        else
            return a->getText() < b->getText(); 
    });
}
void Test::goBackToDefault(){
    for (int i = 0; i < questions.size(); i++){
        questions[i]->goBackToDefault();
    }
}
void Test::attend(){
    cout << name <<":" << endl << endl;
    goBackToDefault();
    int dont_print = 0;
    for (int i = 0; i < questions.size(); i++){
        if(dont_print ==0){
            questions[i]->printQuestion(i+1);
        }
        dont_print = 0;
        cout << "Your answer: ";
        string answer_string;
        getline(cin, answer_string);
        cout << endl;
        if (answer_string =="previous"){
            if(i <= 0){
                cout << "Invalid answer, please try again." << endl;
                i--;
                dont_print = 1;
            }
            else{
                questions[i-1]->removeAnswer();
                i-=2;
            }
        }
        else if (answer_string == "1"|| answer_string == "2" || answer_string == "3" || answer_string == "4" || answer_string.empty()){
            questions[i]->set_answer(answer_string);
        }
        else{
            cout << "Invalid answer, please try again." << endl;
            dont_print = 1;
            i--;
        } 
    }
}
void Test::calculateTotalScore(){
    int sum_corrects = 0; 
    int sum_incorrects = 0;
    int sum_blanks = 0;
    for (auto& t : topics) {
        sum_corrects += t.second.getCorrect();
        sum_incorrects += t.second.getIncorrect();
        sum_blanks += t.second.getBlank();
    }
    cout << "\nTotal results: " ;
    printNumbers(sum_corrects, sum_incorrects, sum_blanks);
    cout << "\nTotal score: " << (sum_corrects * 100.0)/(sum_corrects + sum_incorrects + sum_blanks) << "%." << endl;
}
void Test:: calculateTestsTotalscore(){
    int sum_corrects = 0; 
    int sum_incorrects = 0;
    int sum_blanks = 0;
    for (auto& t : topics) {
        sum_corrects += t.second.getCorrect();
        sum_incorrects += t.second.getIncorrect();
        sum_blanks += t.second.getBlank();
    }
    cout << name <<": " ;
    printNumbers(sum_corrects, sum_incorrects, sum_blanks);
    cout << "Score: " << (sum_corrects * 100.0)/(sum_corrects + sum_incorrects + sum_blanks) << "%." << endl;
}
void Test:: printTopicsScores(){
    for (auto& t : topics) {
        cout << t.first << ": ";
        printNumbers(t.second.getCorrect(), t.second.getIncorrect(), t.second.getBlank());
        cout << "Score: " << t.second.calculateScore() << "%." << endl;
    }
}
void Test::printReportTest(){
    cout << fixed << setprecision(3);
    cout << "Results for " << name << ":"<< endl << endl;
    printTopicsScores();
    calculateTotalScore();
}
void Test::writeTestReportInTopics(){
    for (auto& t : topics) {
        for (int i = 0; i < questions.size(); i++){
            if (questions[i]->getTopic() == t.first){
                if (questions[i]->getAnswerResult() == 1){
                    t.second.addData(0, 1, 0);
                }
                else if (questions[i]->getAnswerResult() == -1){
                    t.second.addData(0, 0, 1);
                }
                else{
                    t.second.addData(1, 0, 0);
                }
            }
        }
        t.second.calculateScore();
    }
}