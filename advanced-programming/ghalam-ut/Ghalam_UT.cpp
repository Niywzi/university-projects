#include "Ghalam_UT.h"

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
