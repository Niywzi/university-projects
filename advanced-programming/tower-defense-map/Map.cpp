#include "Map.hpp"
#include <fstream>

bool Map::loadFromFile(const std::string& filename) {
    std::ifstream file(filename);
    if (!file.is_open()) return false;

    std::string line;
    grid.clear();
    while (std::getline(file, line)) {
        std::vector<CellType> row;
        for (char c : line) {
            switch (c) {
                case 'S': row.push_back(CellType::Start); break;
                case 'F': row.push_back(CellType::End); break;
                case 'O': row.push_back(CellType::Path); break;
                case '-': row.push_back(CellType::TowerPlace); break;
                default:  row.push_back(CellType::Empty); break;
            }
        }
        grid.push_back(row);
    }
    return true;
}

CellType Map::getCell(int row, int col) const {
    return grid[row][col];
}

int Map::getWidth() const {
    return grid.empty() ? 0 : grid[0].size();
}

int Map::getHeight() const {
    return grid.size();
}
