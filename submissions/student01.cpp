// Correct solution
#include <iostream>
using namespace std;

int main() {
    int n;
    cin >> n;
    long long sum = 0, mx = 0;
    for (int i = 0; i < n; i++) {
        long long x;
        cin >> x;
        sum += x;
        if (i == 0 || x > mx) mx = x;
    }
    cout << "Sum: " << sum << endl;
    cout << "Max: " << mx << endl;
    return 0;
}
