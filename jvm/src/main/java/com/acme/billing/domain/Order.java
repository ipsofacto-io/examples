package com.acme.billing.domain;

import com.acme.billing.persistence.OrderStore;

public class Order {
    private final String id;

    public Order(String id) {
        this.id = id;
    }

    public String id() {
        return id;
    }

    // Intentional violation of 0001-domain-free-of-adapters:
    // domain package imports persistence package.
    public String persistenceAdapterName() {
        return OrderStore.class.getSimpleName();
    }
}
