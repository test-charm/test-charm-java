package org.testcharm.jfactory.test.entity;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;

import javax.persistence.*;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "tracking_packages")
@Getter
@Setter
@Accessors(chain = true)
public class TrackingPackage extends BaseEntity {

    @ManyToOne
    private Order order;

    @ManyToOne
    private Warehouse warehouse;

    private String trackingId;

    @OneToMany(mappedBy = "trackingPackage", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("id")
    private List<TrackingPackageLine> packageLines = new ArrayList<>();
}
