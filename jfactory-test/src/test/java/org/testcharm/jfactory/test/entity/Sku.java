package org.testcharm.jfactory.test.entity;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;

import javax.persistence.*;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "skus")
@Getter
@Setter
@Accessors(chain = true)
public class Sku extends BaseEntity {

    @ManyToOne
    private Customer customer;

    private String sku;

    @OneToMany(mappedBy = "sku", cascade = {CascadeType.PERSIST, CascadeType.MERGE})
    private List<SkuMapping> skuMappings = new ArrayList<>();
}
