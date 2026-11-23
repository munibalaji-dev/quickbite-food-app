package com.baluuu.quickbite.dao_Interfaces;

import com.baluuu.quickbite.models.Menu;

import java.util.List;

public interface MenuDAO {
    void addMenu(Menu menu);
    Menu getMenuById(int id);
    void updateMenu(Menu menu);
    void deleteMenuById(int id);
    List<Menu> getAllMenus();
    List<Menu> getAllMenusById(int id);
}
