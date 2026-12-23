#ifndef TEST_H
#define TEST_H
#include <iostream>
#include <vector>
#include <map>
#include <string>
#include <algorithm>
#include "Template.h"
#include "Question.h"
#include "topic.h"
#include "Print.h"
using namespace std;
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
#endif