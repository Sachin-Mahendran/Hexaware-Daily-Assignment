import java.util.*;

class DuplicateOrders {
    public static void main(String[] args) {
        String[][] orders = {
            {"C101","500","2026-10-14 10:15:10"},
            {"C102","750","2026-10-14 10:16:10"},
            {"C101","500","2026-10-14 10:15:45"},
            {"C103","200","2026-10-14 10:18:00"}
        };
        Set<String> seen = new HashSet<>();
        for (String[] order : orders) {
            String minute = order[2].substring(0,16);
            String key = order[0] + "|" + order[1] + "|" + minute;
            if (!seen.add(key)) System.out.println("Duplicate order found: customer " + order[0] + ", amount " + order[1] + ", minute " + minute);
        }
        System.out.println("HashSet checks duplicate keys efficiently.");
    }
}
