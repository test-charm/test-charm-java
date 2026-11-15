package org.testcharm.jfactory.test.entity;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;

import javax.persistence.*;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "warehouse_providers")
@Getter
@Setter
@Accessors(chain = true)
public class WarehouseProvider extends BaseEntity {

    private String name;

    @Enumerated(EnumType.STRING)
    private Provider code;

    @OneToMany(mappedBy = "provider", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Warehouse> warehouses = new ArrayList<>();

    public enum Provider {
        SPREETAIL, RED_STAG, OTHER
    }
}
