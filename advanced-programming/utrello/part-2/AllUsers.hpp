#ifndef AllUSERS_HPP
#define AllUSERS_HPP
#include <vector>
#include "User.hpp"
class AllUsers{
public:
    void signUp(vector<string> tokens, User*& current_user);
    void logIn(vector<string> tokens, User*& current_user);
    void logOut(vector<string> tokens, User*& current_user); 
    void makeJoinEvent(vector<string> tokens, User* current_user, shared_ptr<Holidays> holidays);
    void confirmJoinEvent(vector<string> tokens, User* current_user);
    void rejectJoinEvent(vector<string> tokens, User* current_user);
private:
    void addJointEventForGuests(vector <string> guests, JointEvent* joint_event);
    vector<User*> all_users;
    void pushUser(User* user);
    int joint_event_id = 1;
};
#endif 