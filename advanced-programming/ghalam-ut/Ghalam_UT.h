#ifndef GHALAM_UT_H
#define GHALAM_UT_H
#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <map>
#include <set>
#include <algorithm>
#include <iomanip>
#include "Test.h"
using namespace std;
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
#endif