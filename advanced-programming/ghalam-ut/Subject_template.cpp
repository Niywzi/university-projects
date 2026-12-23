#include "Subject_template.h"
void Subject_template::readSubjectTemplate(string item) {
    stringstream ssi(item);
    getline(ssi, subject_name, ':');
    getline(ssi, difficulty, ':');
    string count_string;
    getline(ssi, count_string, ':');
    count = stoi(count_string);
}
