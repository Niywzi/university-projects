class question{
public:
    void read_from_csv(string path, vector<question>& ghalam_UT.questions);
private:
    string question_text;
    vector<string> options(4);
    int correct_answer;
    string difficulty;
    string topic;
    int answered=0;
    int priority;
}
