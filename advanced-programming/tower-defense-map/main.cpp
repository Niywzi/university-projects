#include <SFML/Graphics.hpp>
#include "Map.hpp"

int main() {
    Map map;
    if (!map.loadFromFile("map.txt")) return 1;

    const int TILE_SIZE = 64;

    sf::RenderWindow window(sf::VideoMode(map.getWidth() * TILE_SIZE, map.getHeight() * TILE_SIZE), "Bloons TD - Map");

    while (window.isOpen()) {
        sf::Event event;
        while (window.pollEvent(event)) {
            if (event.type == sf::Event::Closed)
                window.close();
        }

        window.clear();

        for (int y = 0; y < map.getHeight(); ++y) {
            for (int x = 0; x < map.getWidth(); ++x) {
                sf::RectangleShape rect(sf::Vector2f(TILE_SIZE, TILE_SIZE));
                rect.setPosition(x * TILE_SIZE, y * TILE_SIZE);

                switch (map.getCell(y, x)) {
                    case CellType::Start:
                        rect.setFillColor(sf::Color::Green); break;
                    case CellType::End:
                        rect.setFillColor(sf::Color::Red); break;
                    case CellType::Path:
                        rect.setFillColor(sf::Color(200, 200, 200)); break;
                    case CellType::TowerPlace:
                        rect.setFillColor(sf::Color::Blue); break;
                    default:
                        rect.setFillColor(sf::Color::Black); break;
                }

                window.draw(rect);
            }
        }

        window.display();
    }

    return 0;
}
