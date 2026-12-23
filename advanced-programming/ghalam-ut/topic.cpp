#include "topic.h"
float topic::calculateScore(){
    int total = blank + correct + incorrect;
    if (total == 0){
        return 0;
    }
    else{
        score = (correct * 100.0)/total;
        return score;
    }
}
void topic::addData(int bla, int co, int inco) { blank += bla; correct += co; incorrect += inco; }