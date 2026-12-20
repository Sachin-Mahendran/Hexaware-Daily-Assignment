import java.io.*;
import java.util.*;

class SearchOrders {
    static int linearSearch(int[][] orders, int target) {
        for (int i = 0; i < orders.length; i++)
            if (orders[i][0] == target) return i;
        return -1;
    }
    static int binarySearch(int[][] orders, int target) {
        int low = 0, high = orders.length - 1;
        while (low <= high) {
            int mid = (low + high) / 2;
            if (orders[mid][0] == target) return mid;
            if (orders[mid][0] < target) low = mid + 1;
            else high = mid - 1;
        }
        return -1;
    }
    public static void main(String[] args) throws Exception {
        List<int[]> list = new ArrayList<>();
        try (BufferedReader br = new BufferedReader(new FileReader("data/orders.csv"))) {
            String line; br.readLine();
            while ((line = br.readLine()) != null) {
                String[] p = line.split(",");
                list.add(new int[]{Integer.parseInt(p[0]), Integer.parseInt(p[1])});
            }
        }
        int[][] orders = list.toArray(new int[0][]);
        int target = 25000;
        long start = System.nanoTime();
        int a = linearSearch(orders, target);
        long linearTime = System.nanoTime() - start;
        Arrays.sort(orders, Comparator.comparingInt(x -> x[0]));
        start = System.nanoTime();
        int b = binarySearch(orders, target);
        long binaryTime = System.nanoTime() - start;
        System.out.println("Records loaded: " + orders.length);
        System.out.println("Linear search index: " + a + ", time: " + linearTime + " ns");
        System.out.println("Binary search index: " + b + ", time: " + binaryTime + " ns");
        System.out.println("Binary search needs sorted data and usually checks fewer records.");
    }
}
