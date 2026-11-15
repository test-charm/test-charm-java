package org.testcharm.jfactory.test.entity;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;

import javax.persistence.Entity;
import javax.persistence.OneToOne;
import javax.persistence.Table;

@Entity
@Table(name = "amazon_configs")
@Getter
@Setter
@Accessors(chain = true)
public class AmazonConfig extends BaseEntity {

    @OneToOne
    private Customer customer;

    private String sellerId;

    private boolean available;
}
