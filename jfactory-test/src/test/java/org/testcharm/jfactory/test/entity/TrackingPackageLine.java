package org.testcharm.jfactory.test.entity;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;

import javax.persistence.Entity;
import javax.persistence.ManyToOne;
import javax.persistence.Table;

@Entity
@Table(name = "tracking_package_lines")
@Getter
@Setter
@Accessors(chain = true)
public class TrackingPackageLine extends BaseEntity {

    @ManyToOne
    private TrackingPackage trackingPackage;

    @ManyToOne
    private Sku sku;

    private int quantity;
}
