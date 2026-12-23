#include "UTrello.hpp"

int main(int argc, char* argv[]) {
    shared_ptr<Holidays> holidays = readCSVFile(argv[1]);
    UTrello app(holidays);
    app.handleInput(cin);
    return 0;
}
