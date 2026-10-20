#include <iostream>
#include <array>
#include <cmath>


double f(std::array<double, 2> x) {
    return std::pow(x[0], 2) + std::exp(x[0]) + std::pow(x[1], 4) + std::pow(x[1], 2) - 2 * x[0] * x[1] + 3;
}

std::array<double, 2> df(std::array<double, 2> x) {
    return {2 * x[0] + std::exp(x[0]) - 2 * x[1], 4 * std::pow(x[1], 3) + 2 * x[1] - 2 * x[0]};
}

std::array<std::array<double, 2>, 2> d2f(std::array<double, 2> x) {
    return {{{2 + std::exp(x[0]), -2}, {-2, 12 * std::pow(x[1], 2) + 2}}};
}


int main() {
    std::array<double, 2> x = {1.0, 1.0};
    std::cout << "f(x) = " << f(x) << std::endl;
    std::cout << "df(x) = (" << df(x)[0] << ", " << df(x)[1] << ")" << std::endl;
    std::cout << "d2f(x) = ((" << d2f(x)[0][0] << ", " << d2f(x)[0][1] << "), (" << d2f(x)[1][0] << ", " << d2f(x)[1][1] << "))" << std::endl;
}