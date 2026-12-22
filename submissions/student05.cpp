// Mistake: reads a[0] even when the array is empty (NULL pointer)
#include <iostream>
using namespace std;

int main() {
    int n;
    cin >> n;
    long long *a = NULL;
    if (n > 0) a = new long long[n];
    for (int i = 0; i < n; i++) cin >> a[i];

    long long sum = 0, mx = a[0];
    for (int i = 0; i < n; i++) {
        sum += a[i];
        if (a[i] > mx) mx = a[i];
    }
    cout << "Sum: " << sum << endl;
    cout << "Max: " << mx << endl;
    delete[] a;
    return 0;
}
