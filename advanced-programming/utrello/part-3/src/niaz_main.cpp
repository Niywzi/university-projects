#include "AllUsers.hpp"
#include "functions.hpp"
int main(int argc, char* argv[]) {
    if (argc < 2) {
        cerr << PROVIDE_CSV_MSG << endl;
        return 1;
    }
    shared_ptr<Holidays> holidays =  make_shared<Holidays>();
    holidays = readCSVFile(argv[1]);
    string line;
    User* current_user = nullptr;
    AllUsers all_users;
    while (getline(cin, line)) {
        vector<string> tokens;
        try{
            stringstream ss(line);
            getTokens(ss, tokens);
            if (tokens[0] == POST){
                if (tokens[1] == SIGNUP){
                    all_users.signUp(tokens, current_user);
                }
                else if (tokens[1] == LOGIN){
                    all_users.logIn(tokens, current_user);
                }
                else if (tokens[1] == LOGOUT){
                    all_users.logOut(tokens , current_user);
                }
                else if (tokens[1] == EVENT){
                    denyIfLoggedOut(current_user);
                    current_user->addNormalEvent(tokens, holidays);
                }
                else if (tokens[1] == PERIODIC_EVENT){
                    denyIfLoggedOut(current_user);
                    current_user->addPeriodicEvent(tokens, holidays);    
                }
                else if (tokens[1] == TASK){
                    denyIfLoggedOut(current_user);
                    current_user->addTask(tokens);
                }
                else{
                    throw NotFound();
                }
            }
            else if (tokens[0] == DELETE){
                if (tokens[1] == TASK){
                    denyIfLoggedOut(current_user);
                    current_user->deleteTask(tokens);
                }
                else
                    throw NotFound();
            }
            else if (tokens[0] == PUT){
                if( tokens[1] == TASK){
                    denyIfLoggedOut(current_user);
                    current_user->editTask(tokens);
                }
                else
                    throw NotFound();
            }
            else if (tokens[0] == GET){
                if (tokens[1] == REPORT){
                    denyIfLoggedOut(current_user);
                    current_user->getReport(tokens);
                }
                else
                    throw NotFound();
            }
            else 
                throw BadRequest();
        }
        catch (const std::exception& e) {
            cout << e.what() << endl;
        }
    }
}
