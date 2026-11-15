package org.testcharm.jfactory.test.entity;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;

import javax.persistence.Entity;
import javax.persistence.OneToOne;
import javax.persistence.Table;

@Entity
@Table(name = "receive_infos")
@Getter
@Setter
@Accessors(chain = true)
public class ReceiveInfo extends BaseEntity {

    @OneToOne
    private Order order;

    private String state;
    private String city;
    private String zipCode;
    private String name;
    private String phoneNumber;
    private String addressLine1, addressLine2;
}
