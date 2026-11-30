package com.baluuu.quickbite.models;

import java.util.HashMap;

public class Cart {

    HashMap<Integer, CartItem> items;

    public Cart() {
        items = new HashMap<Integer, CartItem>();
    }

    public HashMap<Integer, CartItem> getItems() {
        return items;
    }

    public void setItems(HashMap<Integer, CartItem> items) {
        this.items = items;
    }




    public void addItem(CartItem cartItem) {

        int menuId = cartItem.getMenuId();

        if(items.containsKey(menuId)){

            CartItem existingCartItem = items.get(menuId);
//            existingCartItem.setQuantity(existingCartItem.getQuantity()+1);

            existingCartItem.setQuantity(
                    existingCartItem.getQuantity() + cartItem.getQuantity()
            );
        }
        else{
            items.put(
                    menuId, cartItem
            );
        }
    }

    public void updateItem(int menuId, int quantity) {

        if(items.containsKey(menuId)) {


            CartItem existingCartItem = items.get(menuId);


            int updatedQuantity = existingCartItem.getQuantity() + quantity;



            if (updatedQuantity <= 0) {
                items.remove(menuId);
            } else {
//                CartItem existingCartItem = items.get(menuId);

//                existingCartItem.setQuantity(existingCartItem.getQuantity() + quantity); // it works even when the user will clicks on - works for reduce so, plus into minus = minus only so it works for both conditions.

                existingCartItem.setQuantity(updatedQuantity);
            }
        }
    }

    public void deleteItem(int menuId) {
        items.remove(menuId);
    }


    public int getTotalQuantity() {
        int total = 0;
        for (CartItem item : items.values()) total += item.getQuantity();
        return total;
    }

    public double getItemTotal() {
        double total = 0;
        for (CartItem item : items.values()) total += item.getPrice() * item.getQuantity();
        return total;
    }
}
