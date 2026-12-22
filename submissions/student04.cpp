// Mistake: loop never ends when n is 0
#include <iostream>
using namespace std;

int main() {
    int n;
    cin >> n;
    long long sum = 0, mx = 0;
    int i = 0;
    do {
        long long x = 0;
        cin >> x;
        sum += x;
        if (i == 0 || x > mx) mx = x;
        i++;
    } while (i != n);
    cout << "Sum: " << sum << endl;
    cout << "Max: " << mx << endl;
    return 0;
}
