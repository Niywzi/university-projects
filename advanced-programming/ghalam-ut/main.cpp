#include <iostream>
#include <sstream>
#include <vector>
#include <string>
#include <map>
#include <set>
#include <algorithm>
#include "Ghalam_UT.h" 

using namespace std;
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
            set<string> set_all_topics =ghalam.getSetAllTopics();
            auto it = set_all_topics.begin();
            string min1_name = *it;
            advance(it, 1);
            string min2_name = *it;
            ghalam.findTwoWorstSubjects(min1_name, min2_name);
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
                string subject_name ;
                ss >> subject_name;
                map<string, topic> difficulties = ghalam.calculateDifficultyScore(subject_name);
                ghalam.printReportSubject(subject_name, difficulties);
                
            }
        }
    }
    
    return 0;
}
