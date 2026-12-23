#ifndef AllUSERS_HPP
#define AllUSERS_HPP
#include <vector>
#include "User.hpp"
class AllUsers{
public:
    void signUp(vector<string> tokens, User*& current_user);
    void logIn(vector<string> tokens, User*& current_user);
    void logOut(vector<string> tokens, User*& current_user);
private:
    vector<User*> all_users;
    void pushUser(User* user);
};
#endif 