package org.testcharm.jfactory.test;

import io.cucumber.core.backend.ObjectFactory;
import io.cucumber.picocontainer.PicoFactory;
import org.testcharm.jfactory.cucumber.JData;

public class CustomPicoFactory implements ObjectFactory {
    private final PicoFactory delegate = new PicoFactory();
    private final JData jData = new JData(new EntityFactory());

    @Override
    public void start() {
        delegate.start();
    }

    @Override
    public void stop() {
        delegate.stop();
    }

    @Override
    public boolean addClass(Class<?> glueClass) {
        return delegate.addClass(glueClass);
    }

    @Override
    @SuppressWarnings("unchecked")
    public <T> T getInstance(Class<T> glueClass) {
        if (glueClass.equals(JData.class))
            return (T) jData;
        return delegate.getInstance(glueClass);
    }
}
