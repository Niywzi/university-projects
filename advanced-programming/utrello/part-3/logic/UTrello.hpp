#ifndef UTRELLO_HPP
#define UTRELLO_HPP
#include "AllUsers.hpp"
#include "functions.hpp"
#include "magic_values.hpp"
#include <memory>
using namespace std;

class UTrello {
public:
    UTrello(shared_ptr<Holidays> holidays);
    void handleInput(istream& input);

private:
    void callHandle(vector<string>& tokens);
    void handlePost(const vector<string>& tokens);
    void handlePut(const vector<string>& tokens);
    void handleDelete(const vector<string>& tokens);
    void handleGet(const vector<string>& tokens);

    shared_ptr<Holidays> holidays;
    User* current_user;
    AllUsers all_users;
};

#endif
