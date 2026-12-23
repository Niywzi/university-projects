#ifndef TEMPLATE_H
#define TEMPLATE_H
#include <iostream>
#include <vector>
#include <string>
using namespace std;
#include "Subject_template.h"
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
#endif