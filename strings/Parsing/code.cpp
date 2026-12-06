bool balanced_brackets(const string &s)
{
    vector<char> st;
    for (char c : s)
    {
        if (c == '(' || c == '[' || c == '{') st.push_back(c);
        else if (c == ')' || c == ']' || c == '}')
        {
            if (st.empty()) return false;
            char open = st.back();
            st.pop_back();
            if ((c == ')' && open != '(') ||
                (c == ']' && open != '[') ||
                (c == '}' && open != '{'))
                return false;
        }
        else return false;
    }
    return st.empty();
}

struct ExpressionParser
{
    const string &s;
    int pos = 0;

    explicit ExpressionParser(const string &input) : s(input) {}

    void spaces()
    {
        while (pos < (int)s.size() && isspace((unsigned char)s[pos])) ++pos;
    }

    long long expression()
    {
        long long value = term();
        while (true)
        {
            spaces();
            if (pos == (int)s.size() || (s[pos] != '+' && s[pos] != '-')) return value;
            char op = s[pos++];
            long long rhs = term();
            value = op == '+' ? value + rhs : value - rhs;
        }
    }

    long long term()
    {
        long long value = factor();
        while (true)
        {
            spaces();
            if (pos == (int)s.size() || s[pos] != '*') return value;
            ++pos;
            value *= factor();
        }
    }

    long long factor()
    {
        spaces();
        if (pos == (int)s.size()) throw invalid_argument("expected a factor");
        if (s[pos] == '+') { ++pos; return factor(); }
        if (s[pos] == '-') { ++pos; return -factor(); }
        if (s[pos] == '(')
        {
            ++pos;
            long long value = expression();
            spaces();
            if (pos == (int)s.size() || s[pos] != ')') throw invalid_argument("missing )");
            ++pos;
            return value;
        }
        if (!isdigit((unsigned char)s[pos])) throw invalid_argument("expected an integer");
        long long value = 0;
        while (pos < (int)s.size() && isdigit((unsigned char)s[pos]))
            value = value * 10 + (s[pos++] - '0');
        return value;
    }

    long long parse()
    {
        long long value = expression();
        spaces();
        if (pos != (int)s.size()) throw invalid_argument("unexpected character");
        return value;
    }
};

// Example: ExpressionParser("-(2 + 3) * 4").parse() returns -20.
