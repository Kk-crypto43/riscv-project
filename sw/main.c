volatile int result;

int main(void) {
    volatile int n = 10;
    int sum = 0;
    for (int i = 1; i <= n; i++)
        sum += i;
    result = sum;
    return 0;
}
