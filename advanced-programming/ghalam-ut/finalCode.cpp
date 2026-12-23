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

class Subject_template {
public:
    Subject_template() {}
    Subject_template(string s, string d, int c) : subject_name(s), difficulty(d), count(c) {}
    void readSubjectTemplate(string item) ;
    string getSubjectName() const { return subject_name; }
    string getDifficulty() const { return difficulty; }
    int getCount() const { return count; }
private:
    string subject_name;
    string difficulty;
    int count;
};
void Subject_template::readSubjectTemplate(string item) {
    stringstream ssi(item);
    getline(ssi, subject_name, ':');
    getline(ssi, difficulty, ':');
    string count_string;
    getline(ssi, count_string, ':');
    count = stoi(count_string);
}

class Template{
public:
    Template() {}
    Template(string n , vector<Subject_template*>& s) : name(n), subject_templates(s) {}
    string get_name() const { return name; }
    vector<Subject_template*> getSubjectTemplates() const { return subject_templates; }
private:
    string name;
    vector<Subject_template*> subject_templates;
};

class topic{
public:
    float calculateScore();
    int getBlank() const { return blank; }
    int getCorrect() const { return correct; }
    int getIncorrect() const { return incorrect; }
    void addData(int bla, int co, int inco);
    void setName(string n) { name = n; }
    string getName() const { return name; }
private:
    string name;
    int blank = 0;
    int correct = 0;
    int incorrect = 0;
    float score = 0;
};
float topic::calculateScore(){
    int total = blank + correct + incorrect;
    if (total == 0){
        return 100.0;
    }
    else{
        score = (correct * 100.0)/total;
        return score;
    }
}
void topic::addData(int bla, int co, int inco) { blank += bla; correct += co; incorrect += inco; }

void printNumbers(int correct, int incorrect, int blank){
    cout << correct << " corrects, " ;
    cout << incorrect << " incorrects and " ;
    cout << blank << " blanks. ";
} 

class Test {
public:
    Test(){}
    Test(string n, Template* t) : name(n), test_template(t) {}
    void generate_test(vector<Question*> sorted_questions);
    void findAttendedTopics();
    string getName() const { return name; }
    Template* getTemplate() const { return test_template; }
    void sortQuestionsforPrint();
    void goBackToDefault();
    void attend();
    void calculateTotalScore();
    void calculateTestsTotalscore();
    void printTopicsScores();
    void printReportTest();
    void writeTestReportInTopics();
private:
    string name;
    map<string, topic> topics;
    Template* test_template;
    vector<Question*> questions;
};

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
            if(i == 0){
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
class Ghalam_UT {
public:
    void read_csv(const string& path);
    void push_question(Question* q) { questions.push_back(q); }
    void push_template(Template* t) { UT_templates.push_back(t); }
    void push_test(Test* t) { UT_tests.push_back(t); }
    void pushAttendedTest(Test* t) { attended_tests.push_back(t); }
    bool doesThisTemplateExist(string template_name);
    bool doesThisTestExist(string test_name);
    set<string> getSetAllTopics() { return all_topics; }
    vector<Question*> getQuestionsVector(){ return questions; }
    Template* getTemplate(string template_name);
    Test* getTest(string test_name) ;
    void sortQuestionsByPriority();
    void findAttendedTopics(string test_name);
    void calculateTopicsScores();
    map<string, topic> calculateDifficultyScore(string subject_name);
    void printReportAll();
    void printReportTests();
    float calculateTotalSubject(map<string,topic> difficulties);
    void printReportSubject(string subject_name, map<string, topic> difficulties);
    void findTwoWorstSubjects(string& min1_name, string& min2_name);

private:
    map<string,topic*> topics;
    vector<Template*> UT_templates;
    vector<Test*> UT_tests;
    vector<Test*> attended_tests;
    vector<Question*> questions;
    set <string> all_topics;

};
bool Ghalam_UT::doesThisTemplateExist(string template_name){
    for (int i = 0; i < UT_templates.size(); i++){
        if (UT_templates[i]->get_name() == template_name){
            return true;
        } 
    }
    return false;
}
bool Ghalam_UT::doesThisTestExist(string test_name){
    for (int i = 0; i < UT_tests.size(); i++){
        if (UT_tests[i]->getName() == test_name){
            return true;
        } 
    }
    return false;
}
void Ghalam_UT::read_csv(const string& path) {
    ifstream csv_file(path);
    if (!csv_file.is_open()) {
        cout << "not_open" << endl;
        return;
    }
    string dataline;
    getline(csv_file, dataline);
    while (getline(csv_file, dataline)) {
        Question* q = new Question();
        q->write_question(dataline);
        push_question(q);
        all_topics.insert(q->getTopic());
    }
    csv_file.close();
}
Template* Ghalam_UT::getTemplate(string template_name) {
    for (int i = 0; i < UT_templates.size(); i++) {
        if (UT_templates[i]->get_name() == template_name) {
            return UT_templates[i];
        }
    }
    return nullptr;
}
Test* Ghalam_UT::getTest(string test_name) {
    for (int i = 0; i < UT_tests.size(); i++) {
        if (UT_tests[i]->getName() == test_name) {
            return UT_tests[i];
        }
    }
    return nullptr;
}
void Ghalam_UT::sortQuestionsByPriority(){
    sort(questions.begin(), questions.end(), [](Question* a, Question* b) {
        int pa = a->getPriority();
        int pb = b->getPriority();
        if(pa != pb){
            return pa > pb;
        }
        return a->getText() < b->getText(); 
    });
}
void Ghalam_UT::findAttendedTopics(string test_name){
    Test* attended_test = getTest(test_name);
    Template* test_template = attended_test->getTemplate();
    vector<Subject_template*> subject_templates = test_template->getSubjectTemplates();
    for (int i = 0; i < subject_templates.size(); i++){
        string subject_name = subject_templates[i]->getSubjectName();
        topic* x = new topic();
        x->setName(subject_name);
        topics[subject_name] = x;
    }
}
void Ghalam_UT::calculateTopicsScores(){
    for (auto& t : topics) {
        for (int i = 0; i < questions.size(); i++){
            string topic_name = questions[i]->getTopic();
            if (topic_name == t.first){
                topics[topic_name]->addData(questions[i]->getBlank(), questions[i]->getCorrect(), questions[i]->getIncorrect());
                topics[topic_name]->calculateScore();
            }
        }
    }
}
map<string, topic> Ghalam_UT::calculateDifficultyScore(string subject_name){
    map<string, topic> difficulties;
    for (int i = 0; i < questions.size(); i++){
        if (questions[i]->getTopic() == subject_name){
            difficulties[questions[i]->getDifficulty()].addData(questions[i]->getBlank(), questions[i]->getCorrect(), questions[i]->getIncorrect());
            difficulties[questions[i]->getDifficulty()].calculateScore();
        }
    }
    return difficulties;
}
void Ghalam_UT::printReportAll(){
    cout << fixed << setprecision(3);
    cout << "Total report:" << endl << endl;
    calculateTopicsScores();
    int sum_corrects = 0; 
    int sum_incorrects = 0;
    int sum_blanks = 0;
    for (auto& t : topics) {
        cout << t.first << ": ";
        sum_corrects += t.second->getCorrect();
        sum_incorrects += t.second->getIncorrect();
        sum_blanks += t.second->getBlank();
        printNumbers(t.second->getCorrect(), t.second->getIncorrect(), t.second->getBlank());
        cout << "Score: " << t.second->calculateScore() << "%." << endl;
    }
    cout << "\nTotal results: " ;
    printNumbers(sum_corrects, sum_incorrects, sum_blanks);
    cout << "\nTotal score: " << (sum_corrects * 100.0)/(sum_corrects + sum_incorrects + sum_blanks) << "%." << endl;
}
void Ghalam_UT::printReportTests(){
    cout << fixed << setprecision(3);
    cout << "Results per attended tests:" << endl << endl;
    for (int i = 0; i < attended_tests.size(); i++){
        attended_tests[i]->calculateTestsTotalscore();
    }
}
float Ghalam_UT::calculateTotalSubject(map<string,topic> difficulties){
    int sum_corrects = 0; 
    int sum_incorrects = 0;
    int sum_blanks = 0;
    for (auto& t : difficulties) {
        sum_corrects += t.second.getCorrect();
        sum_incorrects += t.second.getIncorrect();
        sum_blanks += t.second.getBlank();
    }
    return (sum_corrects * 100.0)/(sum_corrects + sum_incorrects + sum_blanks);
}
void Ghalam_UT::printReportSubject(string subject_name, map<string, topic> difficulties){
    cout << fixed << setprecision(3);
    cout << "Results for " << subject_name << ":" << endl << endl;
    cout << "Easy: " ; printNumbers( difficulties["easy"].getCorrect(), difficulties["easy"].getIncorrect(), difficulties["easy"].getBlank());
    cout << endl << "Medium: " ; printNumbers( difficulties["medium"].getCorrect(), difficulties["medium"].getIncorrect(), difficulties["medium"].getBlank());
    cout << endl << "Hard: " ; printNumbers( difficulties["hard"].getCorrect(), difficulties["hard"].getIncorrect(), difficulties["hard"].getBlank());
    cout <<  "\n\nTotal score: ";
    cout << calculateTotalSubject(difficulties) << "%.\n";
}
void Ghalam_UT::findTwoWorstSubjects(string& min1_name, string& min2_name){
    float min1 = 100;
    float min2 = 100;
    for (auto& t : topics) {
        float total_subject=calculateTotalSubject(calculateDifficultyScore(t.first));
        if(total_subject < min1){
            min2 = min1;
            min2_name = min1_name;
            min1 = total_subject;
            min1_name = t.first;
        }
        else if(total_subject < min2){
            min2 = total_subject;
            min2_name = t.first;
        }
    }
}

string readBetweenQuotations(stringstream& ss){
    string inside_quotations;
    getline(ss , inside_quotations, '\'');
    getline(ss , inside_quotations, '\'');
    return inside_quotations;
}
vector<Subject_template*> makeAutoTemplate(string min1_name, string min2_name){
    vector<Subject_template*> auto_subjects;
    auto_subjects.push_back(new Subject_template(min1_name, "easy", 3));
    auto_subjects.push_back(new Subject_template(min1_name, "medium", 2));
    auto_subjects.push_back(new Subject_template(min1_name, "hard", 1));
    auto_subjects.push_back(new Subject_template(min2_name, "easy", 2));
    auto_subjects.push_back(new Subject_template(min2_name, "medium", 1));
    auto_subjects.push_back(new Subject_template(min2_name, "hard", 1));
    return auto_subjects;
}

int main(int argc, char* argv[]) {
    if (argc < 2) {
        cerr << "Please provide the CSV file path." << endl;
        return 1;
    }
    Ghalam_UT ghalam;
    ghalam.read_csv(argv[1]);
    string line;
    while (getline(cin, line)) {
        stringstream ss(line);
        string command;
        ss >> command;
        string item;
        if ( command == "create_template"){
            string template_name = readBetweenQuotations(ss);
            if(!ghalam.doesThisTemplateExist(template_name)){
                vector<Subject_template*> subjects_of_template;
                while(ss >> item){
                    Subject_template* st = new Subject_template();
                    st->readSubjectTemplate(item);
                    subjects_of_template.push_back(st);
                }
                Template* t = new Template(template_name, subjects_of_template);
                ghalam.push_template(t);
                printf("Template '%s' was created successfully.\n", template_name.c_str());
            }
            else{
            printf("Duplicate name: '%s'\n" , template_name.c_str());
            }
        }
        if (command == "generate_test"){
            string test_name = readBetweenQuotations(ss);
            string template_name = readBetweenQuotations(ss);
            if(ghalam.doesThisTemplateExist(template_name)){
                Test* test = new Test(test_name, ghalam.getTemplate(template_name));
                ghalam.sortQuestionsByPriority();
                test->generate_test(ghalam.getQuestionsVector());
                ghalam.push_test(test);
                printf("Test '%s' was generated successfully.\n", test_name.c_str());
            }
            else{
                printf("Could not find template: '%s'\n", template_name.c_str());
            }

        }
        if ( command == "attend"){
            string test_name = readBetweenQuotations(ss);
            if(ghalam.doesThisTestExist(test_name)){
                Test* test = ghalam.getTest(test_name);
                ghalam.findAttendedTopics(test_name);
                test->findAttendedTopics();
                test->sortQuestionsforPrint();
                test->attend();
                test->writeTestReportInTopics();
                ghalam.pushAttendedTest(test);
                printf("Finished %s.\n", test_name.c_str());
            }
            else{
                printf("Could not find test: '%s'\n", test_name.c_str());
            }
        }
        if (command == "auto_generate"){
            string auto_test_name = readBetweenQuotations(ss);
            set<string> set_all_topics = ghalam.getSetAllTopics();
            auto it = set_all_topics.begin();
            string min1_name = *it;
            advance(it, 1);
            string min2_name = *it;
            cout << min1_name << "  " << min2_name << endl;
            ghalam.findTwoWorstSubjects(min1_name, min2_name);
            cout << min1_name << "  " << min2_name << endl;
            vector<Subject_template*> auto_subjects = makeAutoTemplate(min1_name, min2_name);
            Template* auto_template = new Template(auto_test_name, auto_subjects);
            ghalam.push_template(auto_template);
            Test* auto_test = new Test(auto_test_name, auto_template);
            ghalam.sortQuestionsByPriority();
            auto_test->generate_test(ghalam.getQuestionsVector());
            ghalam.push_test(auto_test);
            printf("Test '%s' was generated successfully.\n", auto_test_name.c_str());
        }
        if (command == "report"){
            string report_type;
            ss >> report_type;
            if (report_type == "all"){
                ghalam.printReportAll();
            }
            if (report_type == "test"){
                string test_name = readBetweenQuotations(ss);
                Test* test = ghalam.getTest(test_name);
                test->printReportTest();
            }
            if (report_type == "tests"){
                ghalam.printReportTests();
            }
            if (report_type == "subject"){
                string subject_name;
                ss >> subject_name;
                map<string, topic> difficulties = ghalam.calculateDifficultyScore(subject_name);
                ghalam.printReportSubject(subject_name, difficulties);
            }
        }
    }
    
    return 0;
}

