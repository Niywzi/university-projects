#pragma once
#include <vector>
#include <string>

enum class CellType {
    Start, End, Path, TowerPlace, Empty
};

class Map {
public:
    bool loadFromFile(const std::string& filename);
    CellType getCell(int row, int col) const;
    int getWidth() const;
    int getHeight() const;

private:
    std::vector<std::vector<CellType>> grid;
};
