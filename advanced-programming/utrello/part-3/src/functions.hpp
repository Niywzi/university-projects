#ifndef functions_hpp
#define functions_hpp
#include "Holidays.hpp"
#include "User.hpp"    
#include "magic_values.hpp"    

class User;
string readBetweenDelimiters(stringstream& ss, char delimiter) ;
shared_ptr<Holidays> readCSVFile(const string& path) ;
void getQuestionMark(string s);
string removeQuotes(string s) ;
void getTokens(stringstream& ss, vector<string>& tokens) ;
string findInformation(string s, vector<string> tokens, bool is_optional = false); ;
void OK();
void denyIfLoggedIn(User* current_user);
void denyIfLoggedOut(User* current_user) ;
void throwIfNotEnoughTokens(const vector<string>& tokens, int expected_size);
string checkCountOfTokensForEvent(const vector<string>& tokens, int expected_size);
Date findDateInTokens(string date_type, const vector<string>& tokens, bool is_optional = false);
void holidayFound(bool holiday_found);
void checkTokensForEditTask(const vector<string>& tokens);
void checkTokensForReport(const vector<string>& tokens);
void printDescription(const string& description);
#endif 