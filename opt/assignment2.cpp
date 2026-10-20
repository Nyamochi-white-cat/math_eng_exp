#include <iostream>
#include <vector>
#include <tuple>
#include <fstream>
#include <cmath>


double gradient_descent(std::function<double(double)> df, double x0, double eps = 1e-6, int max_iter = 1e7) {
    double x = x0;
    double df_x = df(x);
    double t_k;
    for (int iter = 0; iter <= max_iter; ++iter) {
        t_k = 1.0 / (iter + 1.0);
        if (std::abs(df_x) < eps) {
            return x;
        }
        x = x - t_k * df_x;
        df_x = df(x);
    }
    throw std::runtime_error("Gradient descent did not converge within the maximum number of iterations.");
}

double newton_method(std::function<double(double)> df, std::function<double(double)> d2f, double x0, double eps = 1e-6, int max_iter = 1e7) {
    double x = x0;
    double df_x = df(x);
    double d2f_x = d2f(x);
    double t_k = 1.0;
    for (int iter = 0; iter <= max_iter; ++iter) {
        if (std::abs(df_x) < eps) {
            return x;
        }
        if (d2f_x == 0) {
            throw std::runtime_error("Second derivative is zero. Newton's method fails.");
        }
        x = x - df_x / d2f_x * t_k;
        df_x = df(x);
        d2f_x = d2f(x);
    }
    throw std::runtime_error("Newton's method did not converge within the maximum number of iterations.");
}

double f(double x) {
    return 1.0 / 3.0 * std::pow(x, 3) - std::pow(x, 2) - 3 * x + 5 / 3;
}

double df(double x) {
    return std::pow(x, 2) - 2 * x - 3;
}

double d2f(double x) {
    return 2 * x - 2;
}


int main() {
    std::ofstream output_file("data/assignment2_output.dat");
    if (!output_file.is_open()) {
        std::cerr << "Failed to open output file." << std::endl;
        return 1;
    }
    double initial_value = 0.5;
    double gradient_descent_result = gradient_descent(df, initial_value);

    output_file << "Gradient Descent Results" << std::endl;
    output_file << gradient_descent_result << "\t";
    output_file << std::endl;

    double newton_initial_value = 5.0;
    double newton_result = newton_method(df, d2f, newton_initial_value);
    
    output_file << "Newton's Method Results" << std::endl;
    output_file << newton_result << "\t";
    output_file << std::endl;

    output_file.close();
    return 0;
}