#ifndef SUBJECT_TEMPLATE_H
#define SUBJECT_TEMPLATE_H
#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <algorithm>

using namespace std;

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
#endif