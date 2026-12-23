#include <iostream>
#include <string>
using namespace std;

int main(){
    string word;
    int key;
    string encDec;

    getline(cin,word);
    cin >> key >> encDec;
    int bar = key/26;
    for(int i = 0; i < word.length(); i++){
        if (word[i] != ' '){
            if (encDec == "Encrypt"){
                if (word[i]>=97){
                    if (word[i] + key <= 122)
                        word[i] = word[i] + key;
                    else if (word[i] + key > 122)
                        word[i] = word[i] - 26*(bar+1) + key;
                }
                else{
                    if (word[i] + key <= 90)
                        word[i] = word[i] + key;
                    else if (word[i] + key > 90)
                        word[i] = word[i] - 26*(bar+1) + key;
                    
                }
                    
                    
            }
            if (encDec == "Decrypt"){
                if (word[i]>=97){
                    if (word[i] - key >= 97)
                        word[i] = word[i] - key;
                    else if (word[i] - key < 97)
                        word[i] = word[i] + 26*(bar+1) - key;
                }
                else{
                    if (word[i] - key >= 65)
                        word[i] = word[i] - key;
                    else if (word[i] - key < 65)
                        word[i] = word[i] + 26*(bar+1) - key;
                }      
            }
        }
    }
    cout << word;
    return 0;
}