// Correct answer, but with extra spaces and blank lines
#include <iostream>
using namespace std;

int main() {
    int n;
    cin >> n;
    long long sum = 0, mx = 0, x;
    for (int i = 0; i < n; i++) {
        cin >> x;
        sum += x;
        if (i == 0) mx = x;
        else if (x > mx) mx = x;
    }
    cout << "Sum:   " << sum << "   \n\n";
    cout << "Max: " << mx << "\n\n\n";
    return 0;
}
