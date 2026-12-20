import java.time.*;
import java.util.*;

class DuplicateTransactions {
    static class Tx {
        String account,merchant; int amount; LocalDateTime time;
        Tx(String a,int m,String shop,String t){account=a;amount=m;merchant=shop;time=LocalDateTime.parse(t);}
    }
    public static void main(String[] args) {
        Tx[] tx={new Tx("A10",500,"StoreX","2026-10-14T10:00:00"),new Tx("A10",500,"StoreX","2026-10-14T10:00:45"),new Tx("A11",500,"StoreX","2026-10-14T10:00:30")};
        Map<String,List<LocalDateTime>> seen=new HashMap<>();
        for(Tx t:tx){String key=t.account+"|"+t.amount+"|"+t.merchant;
            List<LocalDateTime> times=seen.getOrDefault(key,new ArrayList<>());
            boolean duplicate=false;
            for(LocalDateTime old:times)if(Math.abs(Duration.between(old,t.time).getSeconds())<=60)duplicate=true;
            if(duplicate)System.out.println("Duplicate posting: "+key+" at "+t.time);
            times.add(t.time);seen.put(key,times);
        }
    }
}
