// Mistakes: max starts from 0, and sum is int
#include <iostream>
using namespace std;

int main() {
    int n, x;
    cin >> n;
    int sum = 0, mx = 0;
    for (int i = 0; i < n; i++) {
        cin >> x;
        sum += x;
        if (x > mx) mx = x;
    }
    cout << "Sum: " << sum << endl;
    cout << "Max: " << mx << endl;
    return 0;
}
