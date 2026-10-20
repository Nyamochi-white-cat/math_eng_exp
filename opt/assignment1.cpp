#include <iostream>
#include <fstream>
#include <vector>
#include <functional>
#include <tuple>
#include <stdexcept>
#include <cmath>

std::vector<double> binary_search(std::function<double(double)> f, const std::vector<std::tuple<double, double>>& initial_values, double target = 0.0, double eps = 1e-6) {
    std::vector<double> results;
    for (const std::tuple<double, double>& value : initial_values) {
        auto [a, b] = value;
        double mid = (a + b) / 2.0;
        double f_mid = f(mid);
        if (f(a) >= 0) {
            throw std::invalid_argument("f(a) must be less than 0.");
        }
        if (f(b) <= 0) {
            throw std::invalid_argument("f(b) must be greater than or equal to 0.");
        }
        while (std::abs(f_mid - target) > eps) {
            if (f_mid < target) {
                a = mid;
            } else {
                b = mid;
            }
            mid = (a + b) / 2.0;
            f_mid = f(mid);
        }
        results.push_back(mid);
    }
    return results;
}

std::vector<double> newton_method(std::function<double(double)> f, std::function<double(double)> df, const std::vector<double>& initial_values, double target = 0.0, double eps = 1e-6) {
    std::vector<double> results;
    for (double x0 : initial_values) {
        double x = x0;
        double f_x = f(x);
        while (std::abs(f_x - target) > eps) {
            double df_x = df(x);
            if (df_x == 0) {
                throw std::runtime_error("Derivative is zero. Newton's method fails.");
            }
            x = x - (f_x - target) / df_x;
            f_x = f(x);
        }
        results.push_back(x);
    }
    return results;
}

double f(double x) {
    return std::pow(x, 3) + 2 * std::pow(x, 2) - 5 * x - 6;
}

double df(double x) {
    return 3 * std::pow(x, 2) + 4 * x - 5;
}


int main() {
    std::ofstream output_file("data/assignment1_output.dat");
    if (!output_file.is_open()) {
        std::cerr << "Failed to open output file." << std::endl;
        return 1;
    }
    std::vector<std::tuple<double, double>> initial_values = {std::make_tuple(-4.0, -2.0), std::make_tuple(0.0, -2.0), std::make_tuple(0.0, 3.0)};
    std::vector<double> binary_results = binary_search(f, initial_values);

    output_file << "Binary Search Results" << std::endl;
    for (double result : binary_results) {
        output_file << result << "\t";
    }
    output_file << std::endl;

    std::vector<double> newton_initial_values = {-3.5, -1.5, 2.5};
    std::vector<double> newton_results = newton_method(f, df, newton_initial_values);

    output_file << "Newton's Method Results" << std::endl;
    for (double result : newton_results) {
        output_file << result << "\t";
    }
    output_file << std::endl;

    output_file.close();
    return 0;
}