import java.util.*;

class DoubleBooking {
    public static void main(String[] args) {
        String[][] bookings={{"P101","09:00"},{"P102","09:00"},{"P101","09:00"},{"P101","10:00"}};
        Set<String> booked=new HashSet<>();
        for(String[] b:bookings){String key=b[0]+"|"+b[1];
            if(!booked.add(key))System.out.println("Double booking found: patient "+b[0]+" at "+b[1]);
        }
        System.out.println("A HashSet checks each patient-slot combination efficiently.");
    }
}
