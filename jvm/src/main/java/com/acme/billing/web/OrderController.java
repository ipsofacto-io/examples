package com.acme.billing.web;

import com.acme.billing.domain.Order;

public class OrderController {
    public String show(String id) {
        return new Order(id).id();
    }
}
