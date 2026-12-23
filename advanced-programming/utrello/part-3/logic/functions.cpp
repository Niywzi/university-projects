#include "functions.hpp"
#include "magic_values.hpp"
bool isInteger(const string& s) {
    if (s.empty()) return false;
    size_t start = 0;
    if (s[0] == '-' || s[0] == '+') start = 1; 
    for (size_t i = start; i < s.size(); ++i) {
        if (!isdigit(s[i])) return false;
    }
    return true;
}

string readBetweenDelimiters(stringstream& ss, char delimiter) {
    string inside_quotations;
    getline(ss , inside_quotations, delimiter);
    getline(ss , inside_quotations, delimiter);
    return inside_quotations;
}

shared_ptr<Holidays> readCSVFile(const string& path) {
    shared_ptr<Holidays> holidays_dates = make_shared<Holidays>();
    ifstream csv_file(path);
    if (!csv_file.is_open()) {
        cout << NOT_OPEN_MSG << endl;
    }
    string dataline;
    getline(csv_file, dataline);
    while (getline(csv_file, dataline)) {
        Date* csv_date = new Date(dataline, COMMA);
        holidays_dates->pushHoliday(csv_date);
    }
    csv_file.close();
    return holidays_dates;
}

void getQuestionMark(string s){
    if (s != QUESTION_MARK)
        throw BadRequest();
} 
string removeQuotes(string s) {
    return s.substr(1, s.size() - 2);
}
void getTokens(stringstream& ss, vector<string>& tokens) {
    string token;
    while (ss >> token) {
        if (token.front() == DOUBLE_QUOTE) {
            string value = token;
            while (value.back() != DOUBLE_QUOTE && ss >> token) {
                value += SPACE + token;
            }
            tokens.push_back(removeQuotes(value));
        } else {
            tokens.push_back(token);
        }
    }
    getQuestionMark(tokens[2]);
}


string findInformation(string s, vector<string> tokens, bool is_optional) {
    for (int i = 0; i < tokens.size(); i++) {
        if (tokens[i] == s) {
            if((s == TIME || s == TASK_ID || s == START_TIME || s == DURATION || s == INVITATION_ID) && !isInteger(tokens[i + 1]) ) {
                throw BadRequest();
            }
            if(((s == TIME || s == START_TIME || s == DURATION)&&((stoi(tokens[i+1])<0)||(stoi(tokens[i+1])>23)))||(s==TYPE &&(tokens[i+1]!=EVENT && tokens[i+1]!=PERIODIC_EVENT && tokens[i+1]!= TASK))){throw BadRequest();}
            return tokens[i + 1];
        }
    }
    if(!is_optional)
        throw BadRequest();
    else if(s == TIME){
        return MINUS_ONE;
    }
    else{
        return EMPTY_STRING;
    }
}
void OK(){
    cout << OK_MSG << endl;
}

void denyIfLoggedIn(User* current_user){ 
    if (current_user != nullptr) {
        throw PermissionDenied();
    } 
}
void denyIfLoggedOut(User* current_user) {
    if (current_user == nullptr) {
        throw PermissionDenied();
    }
}
void throwIfNotEnoughTokens(const vector<string>& tokens, int expected_size) {
    if (tokens.size() != expected_size) {
        throw BadRequest();
    }
}

string checkCountOfTokensForEvent(const vector<string>& tokens, int expected_size) {
    string description = EMPTY_STRING;
    if (tokens.size() != expected_size && tokens.size() != expected_size + 2) {
        throw BadRequest();
    }
    if(tokens.size() == expected_size + 2) {
        description = findInformation(DESCRIPTION, tokens);
    }
    return description;
}

Date findDateInTokens(string date_type, const vector<string>& tokens, bool is_optional) {
    string date = findInformation(date_type , tokens, is_optional);
    if(date == EMPTY_STRING) {
        return Date(1, 1, 1);
    }
    Date event_date(date , SLASH);
    return event_date;
}
void holidayFound(bool holiday_found) {
    if(!holiday_found){
        OK();
    }
    else{
        cout << HOLIDAY_FOUND_MSG << endl; 
    }
}
void checkTokensForEditTask(const vector<string>& tokens) {
    if(tokens.size() < 7 || tokens.size() > 13) 
        throw BadRequest();
    for (int i = 3; i < tokens.size(); i+=2) {
        if (tokens[i] != TITLE && tokens[i] != DESCRIPTION && tokens[i] != DATE && tokens[i] != TIME && tokens[i] != TASK_ID) {
            throw BadRequest();
        }
    }
}
void checkTokensForReport(const vector<string>& tokens) {
    if(tokens.size() < 5 || tokens.size() > 9) 
        throw BadRequest();
    for (int i = 3; i < tokens.size(); i+=2) {
        if (tokens[i] != FROM && tokens[i] != TO && tokens[i] != TYPE) {
            throw BadRequest();
        }
    }
}
void printDescription(const string& description) {
    cout << COLON;
    if (description != EMPTY_STRING) {
        cout << SPACE << DOUBLE_QUOTE << description << DOUBLE_QUOTE;
    }
}
