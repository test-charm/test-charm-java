package org.testcharm.jfactory.test.entity;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;

import javax.persistence.Entity;
import javax.persistence.ManyToOne;
import javax.persistence.Table;
import java.math.BigDecimal;

@Entity
@Table(name = "order_lines")
@Getter
@Setter
@Accessors(chain = true)
public class OrderLine extends BaseEntity {

    @ManyToOne
    private Order order;

    @ManyToOne
    private Sku sku;

    private BigDecimal price;

    private int itemQuantity;
}
