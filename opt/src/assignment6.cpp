#include <iostream>
#include <fstream>
#include <array>
#include <tuple>
#include <stdexcept>
#include "osqp.h"


std::array<double, 2> solve_analytical(std::array<std::array<double, 2>, 2> Q, std::array<double, 2> c, std::array<double, 2> A, double b) {
    // OSQPには列ごとのCSC形式で渡す。Qは対称行列の上三角部分のみ。
    OSQPFloat P_x[] = {Q[0][0], Q[0][1], Q[1][1]};
    OSQPInt P_i[] = {0, 0, 1};
    OSQPInt P_p[] = {0, 1, 3};
    OSQPFloat q[] = {c[0], c[1]};
    OSQPFloat A_x[] = {A[0], A[1]};
    OSQPInt A_i[] = {0, 0};
    OSQPInt A_p[] = {0, 1, 2};
    OSQPFloat l[] = {-OSQP_INFTY};
    OSQPFloat u[] = {b};

    OSQPCscMatrix P{}, constraints{};
    OSQPCscMatrix_set_data(&P, 2, 2, 3, P_x, P_i, P_p);
    OSQPCscMatrix_set_data(&constraints, 1, 2, 2, A_x, A_i, A_p);

    OSQPSettings settings{};
    osqp_set_default_settings(&settings);
    settings.verbose = 0;
    settings.eps_abs = 1e-8;
    settings.eps_rel = 1e-8;

    OSQPSolver* solver = nullptr;
    if (osqp_setup(&solver, &P, q, &constraints, l, u, 1, 2, &settings) != 0) {
        if (solver) osqp_cleanup(solver);
        throw std::runtime_error("OSQP setup failed.");
    }
    if (osqp_solve(solver) != 0 || solver->info->status_val != OSQP_SOLVED) {
        osqp_cleanup(solver);
        throw std::runtime_error("OSQP did not find an optimal solution.");
    }

    std::array<double, 2> solution = {solver->solution->x[0], solver->solution->x[1]};
    osqp_cleanup(solver);
    return solution;
}

int main() {
    std::ofstream output_file("data/assignment6.dat");
    std::array<std::array<double, 2>, 2> Q = {{{2, 0}, {0, 1}}};
    std::array<double, 2> c = {-1, -1};
    std::array<double, 2> A = {1, 1};
    double b = 0;
    auto solution = solve_analytical(Q, c, A, b);
    output_file << "Solution: (" << solution[0] << ", " << solution[1] << ")" << std::endl;
    output_file.close();
    return 0;
}
