#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <algorithm>
#include <map>
using namespace std;

vector <string> push_back_null(int biggest_number, vector<string> vector_latex, int i){
    if(i >= biggest_number)
        return vector_latex;
    vector_latex.push_back("");
    return push_back_null(biggest_number, vector_latex, ++i);
}
void add_number(int starting_number, vector <string> out_solve_latex, vector <string>& vector_latex, int i){
    if (i >= starting_number)
        return;
    string x = to_string(starting_number + i) + out_solve_latex[i] ;
    vector_latex.push_back( x );
    return add_number(starting_number, out_solve_latex, vector_latex, ++i);
}
void assemble_frac(int starting_number, vector<string> vector_latex, vector<string>& frac_vector, int i){
    if(i >= starting_number / 2)
        return;
    frac_vector.push_back("+\\frac{"+vector_latex[2*i] + "}{" + vector_latex[2*i+1] + "}");
    return assemble_frac(starting_number, vector_latex, frac_vector, ++i);
}
vector<string> solve_latex(int n, int count_of_operations){
    vector<string> vector_latex;
    int biggest_number = pow(2, n);
    if (n == count_of_operations + 1) {
        vector_latex = push_back_null(biggest_number, vector_latex, 0);
        return vector_latex;
    }
    int starting_number = pow(2, n-1);
    vector<string> out_solve_latex = solve_latex( n + 1, count_of_operations );
    add_number(starting_number, out_solve_latex, vector_latex, 0);
    vector<string> frac_vector;
    if (n == 1){
        frac_vector.push_back(vector_latex[0] );
        return frac_vector;
    }
    assemble_frac(starting_number, vector_latex, frac_vector, 0);
    return frac_vector;
}
int main(){
    int n;
    int count_of_operations;
    cin >> count_of_operations;
    if (count_of_operations ==1){
        cout << 1 << endl;
    }
    else if (count_of_operations > 1 && count_of_operations <= 20){
        cout << solve_latex(1, count_of_operations)[0] << endl;
    }
    return 0;
}