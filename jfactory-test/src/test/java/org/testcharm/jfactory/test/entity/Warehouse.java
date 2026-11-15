package org.testcharm.jfactory.test.entity;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;

import javax.persistence.Entity;
import javax.persistence.ManyToOne;
import javax.persistence.Table;

@Entity(name = "SampleWarehouse")
@Table(name = "warehouses")
@Getter
@Setter
@Accessors(chain = true)
public class Warehouse extends BaseEntity {

    @ManyToOne
    private WarehouseProvider provider;

    private String name;
    private String providerCode;
}
