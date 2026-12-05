#include <iostream>
#include <fstream>
#include <Eigen/Dense>
#include <stdexcept>
#include <vector>
#include <tuple>
#include <algorithm>
#include <chrono>
#include <cmath>


// QR分解をし、行列Q,Rを返す関数
std::tuple<Eigen::MatrixXd, Eigen::MatrixXd> QR_decomposition(const Eigen::MatrixXd& A) {
    const int n = A.rows();
    std::vector<std::vector<Eigen::VectorXd>> b(n, std::vector<Eigen::VectorXd>(n));
    Eigen::MatrixXd Q = Eigen::MatrixXd::Zero(n, n);
    Eigen::MatrixXd R = Eigen::MatrixXd::Zero(n, n);
    for (int j = 0; j < n; ++j) {
        b[0][j] = A.col(j);
        for (int i = 0; i < j; ++i) {
            R(i, j) = Q.col(i).dot(b[i][j]);
            b[i+1][j] = b[i][j] - R(i, j) * Q.col(i);
        }
        R(j, j) = b[j][j].stableNorm();
        Q.col(j) = b[j][j] / R(j,j);
    }
    return std::make_tuple(Q, R);
}

// シフト法・減次を組み合わせたQR法の実装
Eigen::VectorXd hybrid_QR_method(const Eigen::MatrixXd& A, double eps = 1e-6, int max_iter = 1e7) {
    const int n = A.rows();
    Eigen::MatrixXd A_k = A;
    Eigen::VectorXd eigenvalues(n);
    for (int i = n-1; i >= 0; --i) {
        if (i == 0) {
            eigenvalues(0) = A_k(0, 0);
            break;
        }
        int flag = 0;
        // 第nn成分の変化幅が1e-3を下回った際にある程度収束したと判断しシフト法・減次を適用する
        for (int iter = 0; iter <= max_iter; ++iter) {
            double prev_nn = A_k(i, i);
            // QR分解
            auto[Q_k, R_k] = QR_decomposition(A_k);
            A_k = R_k * Q_k;
            if (std::abs(A_k(i, i) - prev_nn) < 1e-3) {
                flag = 1;
                break;
            }
        }
        if (flag == 0) {
            throw std::runtime_error("QR method did not converge within the maximum number of iterations.");
        }
        // シフト法・減次を適用する
        double shift = A_k(i, i);
        Eigen::MatrixXd A_shifted = A_k - shift * Eigen::MatrixXd::Identity(i+1, i+1);
        for (int iter = 0; iter <= max_iter; ++iter) {
            auto[Q_k, R_k] = QR_decomposition(A_shifted);
            A_shifted = R_k * Q_k;
            // 行の収束判定
            double row_conv = A_shifted.block(i, 0, 1, i).cwiseAbs().maxCoeff() / std::abs(A_k(i, i));
            if (row_conv < eps) {
                A_k = A_shifted + shift * Eigen::MatrixXd::Identity(i+1, i+1);
                eigenvalues(i) = A_k(i, i);
                A_k = A_k.topLeftCorner(i, i).eval();
                break;
            }
        }
    }
    return eigenvalues;
}


int main() {
    std::vector<int> mat_sizes = {10, 20, 40, 80};
    Eigen::VectorXd lambdas_true;
    Eigen::MatrixXd eigenvectors;

    for (int n : mat_sizes) {
        std::ofstream outfile("data/assignment7_" + std::to_string(n) + ".dat");
        outfile << "trial" << "\t" << "residual" << "\t" << "diff_lambda" << "\t" << "duration" << std::endl;
        for (int i = 0; i < 100; i++) {
            Eigen::MatrixXd A = Eigen::MatrixXd::Random(n, n);
            A = (A + A.transpose()).eval(); // 実対称行列にする
            Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(A);
            lambdas_true = es.eigenvalues();
            eigenvectors = es.eigenvectors();

            auto start = std::chrono::high_resolution_clock::now();
            Eigen::VectorXd lambdas = hybrid_QR_method(A);
            auto end = std::chrono::high_resolution_clock::now();
            auto duration = std::chrono::duration_cast<std::chrono::microseconds>(end - start);

            // 昇順に並べ替える
            std::sort(lambdas.data(), lambdas.data() + lambdas.size());

            double max_residual_norm = 0.0;
            double max_diff_lambda = 0.0;
            for (int j = 0; j < n; j++) {
                const Eigen::VectorXd v = eigenvectors.col(j);
                max_residual_norm = std::max(
                    max_residual_norm,
                    (A * v - lambdas(j) * v).norm()
                );
                max_diff_lambda = std::max(
                    max_diff_lambda,
                    std::abs(lambdas_true(j) - lambdas(j)) / std::abs(lambdas_true(j))
                );
            }
            outfile << i << "\t" << max_residual_norm << "\t" << max_diff_lambda
                    << "\t" << duration.count() << "\n";
        }
        outfile.close();
    }
    return 0;
}
