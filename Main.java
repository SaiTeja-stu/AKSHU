import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.IOException;
import java.util.StringTokenizer;
import java.util.ArrayList;

public class Main {

    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        String firstLine = br.readLine();
        while (firstLine != null && firstLine.trim().isEmpty()) {
            firstLine = br.readLine();
        }
        if (firstLine == null) {
            System.out.println("Impossible");
            return;
        }

        StringTokenizer st = new StringTokenizer(firstLine);
        int rows = Integer.parseInt(st.nextToken());
        int cols = Integer.parseInt(st.nextToken());

        char[][] board = new char[rows][cols];
        int r = 0, c = 0;

        while (r < rows) {
            if (!st.hasMoreTokens()) {
                String next = br.readLine();
                if (next == null) break;
                st = new StringTokenizer(next);
                continue;
            }
            String tok = st.nextToken();
            for (int i = 0; i < tok.length() && r < rows; i++) {
                board[r][c++] = tok.charAt(i);
                if (c == cols) {
                    c = 0;
                    r++;
                }
            }
        }

        ArrayList<int[]> startCells = new ArrayList<>();
        ArrayList<int[]> goalCells = new ArrayList<>();

        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                char ch = board[i][j];
                if (ch == '1' || ch == 'I' || ch == 'i') {
                    startCells.add(new int[]{i, j});
                } else if (ch == 'L' || ch == 'l') {
                    goalCells.add(new int[]{i, j});
                }
            }
        }

        int length = startCells.size();
        if (length < 2 || length != goalCells.size()) {
            System.out.println("Impossible");
            return;
        }

        startCells.sort((a, b) -> a[0] != b[0] ? a[0] - b[0] : a[1] - b[1]);
        goalCells.sort((a, b) -> a[0] != b[0] ? a[0] - b[0] : a[1] - b[1]);

        int startDir = (startCells.get(0)[0] == startCells.get(length - 1)[0]) ? 0 : 1;
        int goalDir = (goalCells.get(0)[0] == goalCells.get(length - 1)[0]) ? 0 : 1;

        int startR = startCells.get(0)[0];
        int startC = startCells.get(0)[1];
        int goalR = goalCells.get(0)[0];
        int goalC = goalCells.get(0)[1];

        if (startR == goalR && startC == goalC && startDir == goalDir) {
            System.out.println(0);
            return;
        }

        int cap = rows * cols * 2 + 500;
        int[] qRow = new int[cap];
        int[] qCol = new int[cap];
        int[] qDir = new int[cap];
        int[] qCost = new int[cap];
        int head = 0, tail = 0;

        boolean[][][] mark = new boolean[rows][cols][2];

        qRow[tail] = startR;
        qCol[tail] = startC;
        qDir[tail] = startDir;
        qCost[tail] = 0;
        tail++;
        mark[startR][startC][startDir] = true;

        int[] dy = {-1, 1, 0, 0};
        int[] dx = {0, 0, -1, 1};

        int ans = -1;

        while (head < tail) {
            int cr = qRow[head];
            int cc = qCol[head];
            int cd = qDir[head];
            int dist = qCost[head++];

            if (cr == goalR && cc == goalC && cd == goalDir) {
                ans = dist;
                break;
            }

            for (int k = 0; k < 4; k++) {
                int nr = cr + dy[k];
                int nc = cc + dx[k];

                if (isValidPos(board, rows, cols, nr, nc, cd, length)) {
                    if (!mark[nr][nc][cd]) {
                        mark[nr][nc][cd] = true;
                        qRow[tail] = nr;
                        qCol[tail] = nc;
                        qDir[tail] = cd;
                        qCost[tail] = dist + 1;
                        tail++;
                    }
                }
            }

            if (cd == 0) {
                for (int p = 0; p < length; p++) {
                    int topR1 = cr - p;
                    int leftC1 = cc;
                    if (isFreeSquare(board, rows, cols, topR1, leftC1, length)) {
                        int nr = cr - p;
                        int nc = cc + p;
                        if (!mark[nr][nc][1]) {
                            mark[nr][nc][1] = true;
                            qRow[tail] = nr;
                            qCol[tail] = nc;
                            qDir[tail] = 1;
                            qCost[tail] = dist + 1;
                            tail++;
                        }
                    }

                    int topR2 = cr - (length - 1 - p);
                    int leftC2 = cc;
                    if (isFreeSquare(board, rows, cols, topR2, leftC2, length)) {
                        int nr = cr - (length - 1 - p);
                        int nc = cc + p;
                        if (!mark[nr][nc][1]) {
                            mark[nr][nc][1] = true;
                            qRow[tail] = nr;
                            qCol[tail] = nc;
                            qDir[tail] = 1;
                            qCost[tail] = dist + 1;
                            tail++;
                        }
                    }
                }
            } else {
                for (int p = 0; p < length; p++) {
                    int topR1 = cr;
                    int leftC1 = cc - p;
                    if (isFreeSquare(board, rows, cols, topR1, leftC1, length)) {
                        int nr = cr + p;
                        int nc = cc - p;
                        if (!mark[nr][nc][0]) {
                            mark[nr][nc][0] = true;
                            qRow[tail] = nr;
                            qCol[tail] = nc;
                            qDir[tail] = 0;
                            qCost[tail] = dist + 1;
                            tail++;
                        }
                    }

                    int topR2 = cr;
                    int leftC2 = cc - (length - 1 - p);
                    if (isFreeSquare(board, rows, cols, topR2, leftC2, length)) {
                        int nr = cr + p;
                        int nc = cc - (length - 1 - p);
                        if (!mark[nr][nc][0]) {
                            mark[nr][nc][0] = true;
                            qRow[tail] = nr;
                            qCol[tail] = nc;
                            qDir[tail] = 0;
                            qCost[tail] = dist + 1;
                            tail++;
                        }
                    }
                }
            }
        }

        if (ans != -1) {
            System.out.println(ans);
        } else {
            System.out.println("Impossible");
        }
    }

    private static boolean isValidPos(char[][] b, int H, int W, int r, int c, int dir, int len) {
        if (dir == 0) {
            if (r < 0 || r >= H || c < 0 || c + len > W) return false;
            for (int i = 0; i < len; i++) {
                char ch = b[r][c + i];
                if (ch == 'B' || ch == 'b') return false;
            }
            return true;
        } else {
            if (r < 0 || r + len > H || c < 0 || c >= W) return false;
            for (int i = 0; i < len; i++) {
                char ch = b[r + i][c];
                if (ch == 'B' || ch == 'b') return false;
            }
            return true;
        }
    }

    private static boolean isFreeSquare(char[][] b, int H, int W, int topR, int leftC, int len) {
        if (topR < 0 || topR + len > H || leftC < 0 || leftC + len > W) return false;
        for (int i = 0; i < len; i++) {
            for (int j = 0; j < len; j++) {
                char ch = b[topR + i][leftC + j];
                if (ch == 'B' || ch == 'b') return false;
            }
        }
        return true;
    }
}

