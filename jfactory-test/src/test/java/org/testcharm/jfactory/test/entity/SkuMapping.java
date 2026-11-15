package org.testcharm.jfactory.test.entity;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;

import javax.persistence.*;

@Entity
@Table(name = "sku_mappings")
@Getter
@Setter
@Accessors(chain = true)
public class SkuMapping extends BaseEntity {

    @ManyToOne
    private Sku sku;

    @Enumerated(EnumType.STRING)
    private SourceOfSale orderSource;

    private String orderSku;
}
